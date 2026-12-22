import crypto from 'node:crypto';
import http, { IncomingMessage, ServerResponse } from 'node:http';
import { AppError, NotFoundError, ValidationError } from '../domain/errors.js';
import { StocktakingStore } from '../domain/repositories.js';
import { InMemoryStocktakingStore } from '../infrastructure/inMemoryStore.js';
import { AuthService } from '../services/authService.js';
import { CatalogService, CreateProductInput } from '../services/catalogService.js';
import { ChatbotService } from '../services/chatbotService.js';
import {
  RecordScanInput,
  StocktakingService,
} from '../services/stocktakingService.js';

const MAX_BODY_BYTES = 1024 * 1024; // 1 MB payload guard

export interface AppDependencies {
  store?: StocktakingStore;
  tokenSecret?: string;
}

function sendJson(res: ServerResponse, statusCode: number, data: unknown): void {
  const payload = JSON.stringify(data);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(payload),
    'X-Content-Type-Options': 'nosniff',
    'X-Frame-Options': 'DENY',
    'Referrer-Policy': 'no-referrer',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    'Access-Control-Allow-Methods': 'GET, POST, PATCH, PUT, DELETE, OPTIONS',
  });
  res.end(payload);
}

async function readJsonBody<T>(req: IncomingMessage): Promise<T> {
  const chunks: Buffer[] = [];
  let totalBytes = 0;

  for await (const chunk of req) {
    const buf = Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk);
    totalBytes += buf.length;
    if (totalBytes > MAX_BODY_BYTES) {
      throw new ValidationError('Dữ liệu gửi lên vượt quá giới hạn 1 MB.');
    }
    chunks.push(buf);
  }

  if (chunks.length === 0) {
    return {} as T;
  }

  try {
    return JSON.parse(Buffer.concat(chunks).toString('utf8')) as T;
  } catch {
    throw new ValidationError('JSON body không hợp lệ.');
  }
}

export function createAppServer(deps?: AppDependencies): http.Server {
  const store = deps?.store ?? new InMemoryStocktakingStore();
  const secret =
    deps?.tokenSecret ??
    process.env.TOKEN_SECRET ??
    crypto.randomBytes(32).toString('hex');

  const authService = new AuthService(store, secret);
  const catalogService = new CatalogService(store);
  const stocktakingService = new StocktakingService(store);
  const chatbotService = new ChatbotService(store);

  return http.createServer(async (req, res) => {
    try {
      const method = req.method ?? 'GET';
      if (method === 'OPTIONS') {
        sendJson(res, 204, {});
        return;
      }

      const url = new URL(req.url ?? '/', 'http://localhost');
      const path = url.pathname;

      // Health check (public)
      if (method === 'GET' && path === '/api/health') {
        sendJson(res, 200, {
          status: 'ok',
          service: 'ql17m-backend',
          version: '4.0.0',
          timestamp: new Date().toISOString(),
        });
        return;
      }

      // Auth login (public)
      if (method === 'POST' && path === '/api/auth/login') {
        const body = await readJsonBody<{ username?: string; password?: string }>(req);
        const result = authService.login(body.username ?? '', body.password ?? '');
        sendJson(res, 200, result);
        return;
      }

      // All endpoints below require Bearer token
      const actor = authService.authenticateHeader(req.headers.authorization);

      if (method === 'GET' && path === '/api/users') {
        sendJson(res, 200, { items: authService.listUsers() });
        return;
      }

      if (method === 'GET' && path === '/api/products') {
        const items = catalogService.listProducts({
          q: url.searchParams.get('q') ?? undefined,
          category: url.searchParams.get('category') ?? undefined,
          zone: url.searchParams.get('zone') ?? undefined,
        });
        sendJson(res, 200, { items });
        return;
      }

      if (method === 'GET' && path.startsWith('/api/products/lookup/')) {
        const code = decodeURIComponent(path.slice('/api/products/lookup/'.length));
        sendJson(res, 200, catalogService.lookupByCode(code));
        return;
      }

      if (method === 'POST' && path === '/api/products') {
        const body = await readJsonBody<CreateProductInput>(req);
        const created = catalogService.createProduct(body);
        sendJson(res, 201, created);
        return;
      }

      if (method === 'GET' && path === '/api/sessions') {
        sendJson(res, 200, { items: stocktakingService.listSessions() });
        return;
      }

      const scanMatch = /^\/api\/sessions\/([^/]+)\/scans$/.exec(path);
      if (method === 'POST' && scanMatch?.[1]) {
        const sessionId = decodeURIComponent(scanMatch[1]);
        const body = await readJsonBody<Omit<RecordScanInput, 'sessionId'>>(req);
        const record = stocktakingService.recordScan({ ...body, sessionId }, actor);
        sendJson(res, 201, record);
        return;
      }

      const syncMatch = /^\/api\/sessions\/([^/]+)\/sync$/.exec(path);
      if (method === 'POST' && syncMatch?.[1]) {
        const sessionId = decodeURIComponent(syncMatch[1]);
        const body = await readJsonBody<{ items?: Omit<RecordScanInput, 'sessionId'>[] }>(
          req,
        );
        const result = stocktakingService.syncOfflineBatch(
          sessionId,
          body.items ?? [],
          actor,
        );
        sendJson(res, 200, result);
        return;
      }

      const reconMatch = /^\/api\/sessions\/([^/]+)\/reconciliation$/.exec(path);
      if (method === 'GET' && reconMatch?.[1]) {
        const sessionId = decodeURIComponent(reconMatch[1]);
        sendJson(res, 200, stocktakingService.buildReconciliation(sessionId));
        return;
      }

      const approveMatch = /^\/api\/sessions\/([^/]+)\/approve$/.exec(path);
      if (method === 'POST' && approveMatch?.[1]) {
        const sessionId = decodeURIComponent(approveMatch[1]);
        const body = await readJsonBody<{ reasonType?: string; reasonText?: string }>(
          req,
        );
        const result = stocktakingService.approveAdjustment(
          sessionId,
          body.reasonType ?? '',
          body.reasonText ?? '',
          actor,
        );
        sendJson(res, 200, result);
        return;
      }

      if (method === 'GET' && path === '/api/audit-logs') {
        sendJson(res, 200, { items: stocktakingService.listAuditLogs() });
        return;
      }

      if (method === 'GET' && path === '/api/chatbot/config') {
        sendJson(res, 200, chatbotService.getConfig());
        return;
      }

      if (method === 'PATCH' && path === '/api/chatbot/config') {
        const body = await readJsonBody<{ enabled?: boolean }>(req);
        if (typeof body.enabled !== 'boolean') {
          throw new ValidationError('Trường "enabled" phải là boolean.');
        }
        sendJson(res, 200, chatbotService.toggleEnabled(body.enabled, actor));
        return;
      }

      if (method === 'POST' && path === '/api/chatbot/ask') {
        const body = await readJsonBody<{ question?: string }>(req);
        sendJson(res, 200, chatbotService.ask(body.question ?? '', actor));
        return;
      }

      if (method === 'GET' && path === '/api/chatbot/logs') {
        sendJson(res, 200, { items: chatbotService.listLogs() });
        return;
      }

      throw new NotFoundError(`Endpoint ${method} ${path} không tồn tại.`);
    } catch (err) {
      if (err instanceof AppError) {
        sendJson(res, err.statusCode, {
          error: err.code,
          message: err.message,
          details: err.details,
        });
        return;
      }
      sendJson(res, 500, {
        error: 'INTERNAL_ERROR',
        message: 'Lỗi máy chủ nội bộ.',
      });
    }
  });
}
