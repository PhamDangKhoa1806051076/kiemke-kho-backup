import crypto from 'node:crypto';
import {
  ReconciliationLine,
  ScanRecordEntity,
  SessionEntity,
} from '../domain/entities.js';
import {
  ConflictError,
  ForbiddenError,
  NotFoundError,
  ValidationError,
} from '../domain/errors.js';
import { StocktakingStore } from '../domain/repositories.js';
import { TokenPayload } from '../infrastructure/security.js';

export type DuplicateResolution = 'accumulate' | 'replace';

export interface RecordScanInput {
  sessionId: string;
  sku: string;
  location: string;
  actualQty: number;
  defective?: boolean;
  clientRecordId?: string;
  resolution?: DuplicateResolution;
}

export interface ReconciliationReport {
  sessionId: string;
  totalChecked: number;
  matchCount: number;
  surplusCount: number;
  deficitCount: number;
  netValueDiff: number;
  lines: ReconciliationLine[];
}

export class StocktakingService {
  constructor(private readonly store: StocktakingStore) {}

  listSessions(): SessionEntity[] {
    return this.store.listSessions();
  }

  recordScan(input: RecordScanInput, actor: TokenPayload): ScanRecordEntity {
    if (!Number.isInteger(input.actualQty) || input.actualQty < 0) {
      throw new ValidationError('Số lượng thực tế phải là số nguyên không âm.');
    }

    const session = this.store.findSessionById(input.sessionId);
    if (!session) {
      throw new NotFoundError(`Không tìm thấy phiên kiểm kê "${input.sessionId}".`);
    }

    const product = this.store.findProductBySku(input.sku);
    if (!product) {
      throw new NotFoundError(`Không tìm thấy SKU "${input.sku}".`);
    }

    // Idempotent offline sync: return existing record if clientRecordId was already processed.
    if (input.clientRecordId) {
      const existingByClient = this.store.findScanByClientRecordId(
        input.clientRecordId,
      );
      if (existingByClient) {
        return existingByClient;
      }
    }

    const existing = this.store.findScanBySessionAndSku(session.id, product.sku);
    if (existing && !input.resolution) {
      throw new ConflictError(
        `Mã ${product.sku} đã được quét trong phiên ${session.code}. Vui lòng chọn accumulate hoặc replace.`,
        {
          sku: product.sku,
          previousQty: existing.actualQty,
          incomingQty: input.actualQty,
          previousBy: existing.scannedBy,
          previousAt: existing.scannedAt,
        },
      );
    }

    const now = new Date().toISOString();
    const finalQty =
      existing && input.resolution === 'accumulate'
        ? existing.actualQty + input.actualQty
        : input.actualQty;

    const record: ScanRecordEntity = {
      id: existing?.id ?? `sc-${crypto.randomUUID().slice(0, 8)}`,
      clientRecordId: input.clientRecordId,
      sessionId: session.id,
      sku: product.sku,
      location: input.location.trim() || product.location,
      actualQty: finalQty,
      defective: Boolean(input.defective),
      scannedBy: actor.fullName,
      scannedAt: now,
    };

    this.store.saveScan(record);
    this.store.appendAuditLog({
      id: `aud-${crypto.randomUUID().slice(0, 8)}`,
      timestamp: now,
      actorId: actor.sub,
      actorName: actor.fullName,
      role: actor.role,
      action: existing
        ? input.resolution === 'accumulate'
          ? 'duplicate_accumulate'
          : 'duplicate_replace'
        : 'record_scan',
      target: `${session.code}:${product.sku}`,
      detail: existing
        ? `SL trước: ${existing.actualQty} -> SL sau: ${finalQty}`
        : `SL ghi nhận: ${finalQty}`,
    });

    return record;
  }

  syncOfflineBatch(
    sessionId: string,
    items: Omit<RecordScanInput, 'sessionId'>[],
    actor: TokenPayload,
  ): { syncedCount: number; records: ScanRecordEntity[] } {
    if (!Array.isArray(items) || items.length === 0) {
      throw new ValidationError('Danh sách bản ghi đồng bộ không được rỗng.');
    }
    const records = items.map((item) =>
      this.recordScan(
        {
          ...item,
          sessionId,
          resolution: item.resolution ?? 'accumulate',
        },
        actor,
      ),
    );
    return { syncedCount: records.length, records };
  }

  buildReconciliation(sessionId: string): ReconciliationReport {
    const session = this.store.findSessionById(sessionId);
    if (!session) {
      throw new NotFoundError(`Không tìm thấy phiên kiểm kê "${sessionId}".`);
    }

    const scans = this.store.listScansBySession(sessionId);
    let matchCount = 0;
    let surplusCount = 0;
    let deficitCount = 0;
    let netValueDiff = 0;

    const lines: ReconciliationLine[] = scans.map((scan) => {
      const product = this.store.findProductBySku(scan.sku);
      const bookQty = product?.bookQty ?? 0;
      const unitPrice = product?.unitPrice ?? 0;
      const diffQty = scan.actualQty - bookQty;
      const diffValue = diffQty * unitPrice;

      let type: ReconciliationLine['type'] = 'match';
      if (diffQty > 0) {
        type = 'surplus';
        surplusCount += 1;
      } else if (diffQty < 0) {
        type = 'deficit';
        deficitCount += 1;
      } else {
        matchCount += 1;
      }
      netValueDiff += diffValue;

      return {
        sku: scan.sku,
        productName: product?.name ?? scan.sku,
        location: scan.location,
        bookQty,
        actualQty: scan.actualQty,
        diffQty,
        diffValue,
        type,
        checkedBy: scan.scannedBy,
      };
    });

    return {
      sessionId,
      totalChecked: lines.length,
      matchCount,
      surplusCount,
      deficitCount,
      netValueDiff,
      lines,
    };
  }

  approveAdjustment(
    sessionId: string,
    reasonType: string,
    reasonText: string,
    actor: TokenPayload,
  ): { session: SessionEntity; approvedAt: string } {
    if (actor.role !== 'manager' && actor.role !== 'admin') {
      throw new ForbiddenError('Chỉ Quản lý kho hoặc Quản trị hệ thống mới được duyệt.');
    }

    const session = this.store.findSessionById(sessionId);
    if (!session) {
      throw new NotFoundError(`Không tìm thấy phiên kiểm kê "${sessionId}".`);
    }

    const trimmedReason = reasonText.trim();
    if (trimmedReason.length < 20) {
      throw new ValidationError('Lý do điều chỉnh bắt buộc tối thiểu 20 ký tự.');
    }

    const now = new Date().toISOString();
    const updated: SessionEntity = { ...session, status: 'completed' };
    this.store.saveSession(updated);

    this.store.appendAuditLog({
      id: `aud-${crypto.randomUUID().slice(0, 8)}`,
      timestamp: now,
      actorId: actor.sub,
      actorName: actor.fullName,
      role: actor.role,
      action: 'approve_adjustment',
      target: session.code,
      detail: `[${reasonType.trim() || 'Khác'}] ${trimmedReason}`,
    });

    return { session: updated, approvedAt: now };
  }

  listAuditLogs() {
    return this.store.listAuditLogs();
  }
}
