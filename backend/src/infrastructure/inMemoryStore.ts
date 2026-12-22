import {
  AuditLogEntity,
  ChatbotConfigEntity,
  ChatbotLogEntity,
  ProductEntity,
  ScanRecordEntity,
  SessionEntity,
  UserEntity,
} from '../domain/entities.js';
import { StocktakingStore } from '../domain/repositories.js';
import { hashPassword } from './security.js';

/** High-speed O(1) indexed in-memory store seeded with QL17-M MVP data. */
export class InMemoryStocktakingStore implements StocktakingStore {
  private readonly usersById = new Map<string, UserEntity>();
  private readonly usersByUsername = new Map<string, UserEntity>();

  private readonly productsBySku = new Map<string, ProductEntity>();
  private readonly skuByBarcode = new Map<string, string>();

  private readonly sessionsById = new Map<string, SessionEntity>();
  private readonly scansBySession = new Map<string, Map<string, ScanRecordEntity>>();
  private readonly scansByClientId = new Map<string, ScanRecordEntity>();

  private readonly auditLogs: AuditLogEntity[] = [];
  private readonly chatbotLogs: ChatbotLogEntity[] = [];
  private chatbotConfig: ChatbotConfigEntity = {
    enabled: true,
    autoShutoffOnBudget: true,
    monthlySpentVnd: 412000,
    monthlyBudgetVnd: 600000,
  };

  constructor(options?: { seedDemoPassword?: string }) {
    const demoPass = options?.seedDemoPassword ?? 'Ql17mDemo@2026';
    const passwordHash = hashPassword(demoPass);

    const seedUsers: UserEntity[] = [
      {
        id: 'u-an',
        username: 'nv.an.kho',
        fullName: 'Nguyễn Văn An',
        role: 'staff',
        active: true,
        passwordHash,
        lastLoginAt: '2026-12-12T10:42:00.000Z',
      },
      {
        id: 'u-tam',
        username: 'nv.tam.kho',
        fullName: 'Lê Minh Tâm',
        role: 'staff',
        active: true,
        passwordHash,
        lastLoginAt: '2026-12-12T09:15:00.000Z',
      },
      {
        id: 'u-binh',
        username: 'ql.binh',
        fullName: 'Trần Thị Bình',
        role: 'manager',
        active: true,
        passwordHash,
        lastLoginAt: '2026-12-12T10:50:00.000Z',
      },
      {
        id: 'u-admin',
        username: 'admin.ql17m',
        fullName: 'Quản trị viên',
        role: 'admin',
        active: true,
        passwordHash,
        lastLoginAt: '2026-12-12T08:00:00.000Z',
      },
    ];

    for (const user of seedUsers) {
      this.usersById.set(user.id, user);
      this.usersByUsername.set(user.username.toLowerCase(), user);
    }

    const seedProducts: ProductEntity[] = [
      {
        id: 'p1',
        sku: 'NC-COCA330',
        name: 'Coca-Cola lon 330ml',
        barcode: '8935049501336',
        barcodeType: 'EAN-13',
        unit: 'Lon',
        bookQty: 360,
        unitPrice: 9500,
        location: 'A1-02',
        category: 'Đồ uống',
        zone: 'Khu A',
      },
      {
        id: 'p2',
        sku: 'NU-AQ500',
        name: 'Nước suối Aqua 500ml',
        barcode: '8934588012345',
        barcodeType: 'EAN-13',
        unit: 'Chai',
        bookQty: 240,
        unitPrice: 5000,
        location: 'A2-03',
        category: 'Đồ uống',
        zone: 'Khu A',
      },
      {
        id: 'p3',
        sku: 'SU-TH180',
        name: 'Sữa TH true milk 180ml',
        barcode: '8935217400126',
        barcodeType: 'EAN-13',
        unit: 'Hộp',
        bookQty: 480,
        unitPrice: 7500,
        location: 'A2-05',
        category: 'Đồ uống',
        zone: 'Khu A',
      },
      {
        id: 'p4',
        sku: 'BI-TIG330',
        name: 'Bia Tiger lon 330ml',
        barcode: '8934822101336',
        barcodeType: 'EAN-13',
        unit: 'Lon',
        bookQty: 288,
        unitPrice: 17000,
        location: 'A3-01',
        category: 'Đồ uống',
        zone: 'Khu A',
      },
      {
        id: 'p5',
        sku: 'TR-C2-455',
        name: 'Trà xanh C2 455ml',
        barcode: '8934588024553',
        barcodeType: 'EAN-13',
        unit: 'Chai',
        bookQty: 200,
        unitPrice: 9000,
        location: 'A1-05',
        category: 'Đồ uống',
        zone: 'Khu A',
      },
    ];

    for (const product of seedProducts) {
      this.saveProduct(product);
    }

    const seedSessions: SessionEntity[] = [
      {
        id: 'PKK-2026-1215',
        code: 'PKK-2026-1215',
        title: 'Kiểm kê định kỳ – Khu A (Kệ A1–A6)',
        zone: 'Khu A',
        status: 'in_progress',
        deadline: '2026-12-12T17:00:00.000Z',
        totalSkuCount: 240,
        assignedUserIds: ['u-an', 'u-tam'],
      },
      {
        id: 'PKK-2026-1216',
        code: 'PKK-2026-1216',
        title: 'Kiểm đột xuất – Nhóm Đồ uống',
        zone: 'Khu B',
        status: 'in_progress',
        deadline: '2026-12-12T12:00:00.000Z',
        totalSkuCount: 60,
        assignedUserIds: ['u-an'],
      },
    ];

    for (const session of seedSessions) {
      this.saveSession(session);
    }

    this.saveScan({
      id: 'sc-1',
      sessionId: 'PKK-2026-1215',
      sku: 'NC-COCA330',
      location: 'A1-02',
      actualQty: 342,
      defective: false,
      scannedBy: 'Nguyễn Văn An',
      scannedAt: '2026-12-12T10:12:00.000Z',
    });
    this.saveScan({
      id: 'sc-2',
      sessionId: 'PKK-2026-1215',
      sku: 'NU-AQ500',
      location: 'A2-03',
      actualQty: 228,
      defective: false,
      scannedBy: 'Nguyễn Văn An',
      scannedAt: '2026-12-12T10:42:00.000Z',
    });
    this.saveScan({
      id: 'sc-3',
      sessionId: 'PKK-2026-1215',
      sku: 'SU-TH180',
      location: 'A2-05',
      actualQty: 492,
      defective: false,
      scannedBy: 'Lê Minh Tâm',
      scannedAt: '2026-12-12T10:45:00.000Z',
    });
    this.saveScan({
      id: 'sc-4',
      sessionId: 'PKK-2026-1215',
      sku: 'TR-C2-455',
      location: 'A1-05',
      actualQty: 200,
      defective: false,
      scannedBy: 'Nguyễn Văn An',
      scannedAt: '2026-12-12T10:48:00.000Z',
    });
  }

  findUserByUsername(username: string): UserEntity | undefined {
    return this.usersByUsername.get(username.toLowerCase());
  }

  findUserById(id: string): UserEntity | undefined {
    return this.usersById.get(id);
  }

  listUsers(): UserEntity[] {
    return Array.from(this.usersById.values());
  }

  updateUserLastLogin(id: string, isoTime: string): void {
    const user = this.usersById.get(id);
    if (user) {
      user.lastLoginAt = isoTime;
    }
  }

  listProducts(): ProductEntity[] {
    return Array.from(this.productsBySku.values());
  }

  findProductBySku(sku: string): ProductEntity | undefined {
    return this.productsBySku.get(sku.toUpperCase());
  }

  findProductByBarcode(barcode: string): ProductEntity | undefined {
    const sku = this.skuByBarcode.get(barcode);
    return sku ? this.productsBySku.get(sku) : undefined;
  }

  saveProduct(product: ProductEntity): void {
    const normalizedSku = product.sku.toUpperCase();
    const record: ProductEntity = { ...product, sku: normalizedSku };
    this.productsBySku.set(normalizedSku, record);
    this.skuByBarcode.set(record.barcode, normalizedSku);
  }

  listSessions(): SessionEntity[] {
    return Array.from(this.sessionsById.values());
  }

  findSessionById(id: string): SessionEntity | undefined {
    return this.sessionsById.get(id);
  }

  saveSession(session: SessionEntity): void {
    this.sessionsById.set(session.id, { ...session });
  }

  listScansBySession(sessionId: string): ScanRecordEntity[] {
    const map = this.scansBySession.get(sessionId);
    return map ? Array.from(map.values()) : [];
  }

  findScanBySessionAndSku(sessionId: string, sku: string): ScanRecordEntity | undefined {
    return this.scansBySession.get(sessionId)?.get(sku.toUpperCase());
  }

  findScanByClientRecordId(clientRecordId: string): ScanRecordEntity | undefined {
    return this.scansByClientId.get(clientRecordId);
  }

  saveScan(record: ScanRecordEntity): void {
    const normalizedSku = record.sku.toUpperCase();
    const stored: ScanRecordEntity = { ...record, sku: normalizedSku };
    let sessionMap = this.scansBySession.get(record.sessionId);
    if (!sessionMap) {
      sessionMap = new Map<string, ScanRecordEntity>();
      this.scansBySession.set(record.sessionId, sessionMap);
    }
    sessionMap.set(normalizedSku, stored);
    if (stored.clientRecordId) {
      this.scansByClientId.set(stored.clientRecordId, stored);
    }
  }

  appendAuditLog(entry: AuditLogEntity): void {
    this.auditLogs.push({ ...entry });
  }

  listAuditLogs(): AuditLogEntity[] {
    return this.auditLogs.map((entry) => ({ ...entry }));
  }

  getChatbotConfig(): ChatbotConfigEntity {
    return { ...this.chatbotConfig };
  }

  updateChatbotConfig(patch: Partial<ChatbotConfigEntity>): ChatbotConfigEntity {
    this.chatbotConfig = { ...this.chatbotConfig, ...patch };
    return this.getChatbotConfig();
  }

  appendChatbotLog(entry: ChatbotLogEntity): void {
    this.chatbotLogs.push({ ...entry });
  }

  listChatbotLogs(): ChatbotLogEntity[] {
    return this.chatbotLogs.map((entry) => ({ ...entry }));
  }
}
