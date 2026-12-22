import assert from 'node:assert/strict';
import http from 'node:http';
import { AddressInfo } from 'node:net';
import { after, before, describe, it } from 'node:test';
import { createAppServer } from '../src/http/router.js';
import { InMemoryStocktakingStore } from '../src/infrastructure/inMemoryStore.js';
import {
  hashPassword,
  maskPii,
  signToken,
  verifyPassword,
  verifyToken,
} from '../src/infrastructure/security.js';

describe('Security helpers', () => {
  it('hashes and verifies passwords with scrypt and timingSafeEqual', () => {
    const hash = hashPassword('MyStrongPass@2026');
    assert.equal(verifyPassword('MyStrongPass@2026', hash), true);
    assert.equal(verifyPassword('WrongPass', hash), false);
  });

  it('rejects tampered tokens', () => {
    const secret = 'test-secret-123';
    const token = signToken(
      { sub: 'u1', username: 'test', fullName: 'Test', role: 'staff' },
      secret,
    );
    assert.ok(verifyToken(token, secret));
    assert.equal(verifyToken(`${token}x`, secret), null);
    assert.equal(verifyToken(token, 'other-secret'), null);
  });

  it('masks emails and Vietnamese phone numbers', () => {
    const out = maskPii('Liên hệ an@example.com hoặc 0912345678 để hỗ trợ.');
    assert.equal(out.includes('an@example.com'), false);
    assert.equal(out.includes('0912345678'), false);
    assert.equal(out.includes('[EMAIL_MASKED]'), true);
    assert.equal(out.includes('[PHONE_MASKED]'), true);
  });
});

describe('QL17-M Backend HTTP API', () => {
  let server: http.Server;
  let baseUrl: string;
  const demoPass = 'Ql17mDemo@2026';

  async function request(
    path: string,
    options: { method?: string; token?: string; body?: unknown } = {},
  ) {
    const headers: Record<string, string> = {};
    if (options.token) headers.Authorization = `Bearer ${options.token}`;
    if (options.body !== undefined) headers['Content-Type'] = 'application/json';

    const res = await fetch(`${baseUrl}${path}`, {
      method: options.method ?? 'GET',
      headers,
      body: options.body !== undefined ? JSON.stringify(options.body) : undefined,
    });
    const json = (await res.json()) as Record<string, unknown>;
    return { status: res.status, headers: res.headers, json };
  }

  async function loginAs(username: string): Promise<string> {
    const res = await request('/api/auth/login', {
      method: 'POST',
      body: { username, password: demoPass },
    });
    assert.equal(res.status, 200);
    return res.json.token as string;
  }

  before(async () => {
    const store = new InMemoryStocktakingStore({ seedDemoPassword: demoPass });
    server = createAppServer({ store, tokenSecret: 'unit-test-secret' });
    await new Promise<void>((resolve) => server.listen(0, resolve));
    const addr = server.address() as AddressInfo;
    baseUrl = `http://127.0.0.1:${addr.port}`;
  });

  after(async () => {
    await new Promise<void>((resolve) => server.close(() => resolve()));
  });

  it('serves health check with security headers', async () => {
    const res = await request('/api/health');
    assert.equal(res.status, 200);
    assert.equal(res.json.status, 'ok');
    assert.equal(res.headers.get('x-content-type-options'), 'nosniff');
    assert.equal(res.headers.get('x-frame-options'), 'DENY');
  });

  it('protects private endpoints and rejects invalid credentials', async () => {
    const unauth = await request('/api/sessions');
    assert.equal(unauth.status, 401);

    const badLogin = await request('/api/auth/login', {
      method: 'POST',
      body: { username: 'nv.an.kho', password: 'wrong' },
    });
    assert.equal(badLogin.status, 401);
  });

  it('supports barcode lookup, duplicate scan warning, and accumulate/replace', async () => {
    const staffToken = await loginAs('nv.an.kho');

    const product = await request('/api/products/lookup/8934588012345', {
      token: staffToken,
    });
    assert.equal(product.status, 200);
    assert.equal(product.json.sku, 'NU-AQ500');

    // NU-AQ500 already scanned at 228 in seed data -> conflict warning
    const dup = await request('/api/sessions/PKK-2026-1215/scans', {
      method: 'POST',
      token: staffToken,
      body: { sku: 'NU-AQ500', location: 'A2-03', actualQty: 12 },
    });
    assert.equal(dup.status, 409);

    const acc = await request('/api/sessions/PKK-2026-1215/scans', {
      method: 'POST',
      token: staffToken,
      body: {
        sku: 'NU-AQ500',
        location: 'A2-03',
        actualQty: 12,
        resolution: 'accumulate',
      },
    });
    assert.equal(acc.status, 201);
    assert.equal(acc.json.actualQty, 240);
  });

  it('handles idempotent offline batch sync without double counting', async () => {
    const staffToken = await loginAs('nv.an.kho');
    const batch = {
      items: [
        {
          clientRecordId: 'offline-001',
          sku: 'BI-TIG330',
          location: 'A3-01',
          actualQty: 264,
        },
      ],
    };

    const first = await request('/api/sessions/PKK-2026-1215/sync', {
      method: 'POST',
      token: staffToken,
      body: batch,
    });
    assert.equal(first.status, 200);

    const retry = await request('/api/sessions/PKK-2026-1215/sync', {
      method: 'POST',
      token: staffToken,
      body: batch,
    });
    assert.equal(retry.status, 200);
    const records = retry.json.records as { actualQty: number }[];
    assert.equal(records[0]?.actualQty, 264);
  });

  it('enforces RBAC and mandatory >=20 char reason on adjustment approval', async () => {
    const staffToken = await loginAs('nv.an.kho');
    const managerToken = await loginAs('ql.binh');

    const forbidden = await request('/api/sessions/PKK-2026-1215/approve', {
      method: 'POST',
      token: staffToken,
      body: {
        reasonType: 'Hao hụt',
        reasonText: 'Lý do đủ dài hơn 20 ký tự nhưng sai vai trò.',
      },
    });
    assert.equal(forbidden.status, 403);

    const tooShort = await request('/api/sessions/PKK-2026-1215/approve', {
      method: 'POST',
      token: managerToken,
      body: { reasonType: 'Hao hụt', reasonText: 'Quá ngắn' },
    });
    assert.equal(tooShort.status, 400);

    const approved = await request('/api/sessions/PKK-2026-1215/approve', {
      method: 'POST',
      token: managerToken,
      body: {
        reasonType: 'Hao hụt / hư hỏng',
        reasonText:
          'Đã kiểm lại lần 2 ngày 12/12: 24 lon Bia Tiger móp méo đã chuyển kho hàng lỗi.',
      },
    });
    assert.equal(approved.status, 200);
    assert.equal(
      (approved.json.session as { status: string }).status,
      'completed',
    );

    const logs = await request('/api/audit-logs', { token: managerToken });
    assert.equal(logs.status, 200);
    assert.ok((logs.json.items as unknown[]).length >= 1);
  });

  it('guards Chatbot AI scope, masks PII, and obeys emergency kill switch', async () => {
    const staffToken = await loginAs('nv.an.kho');
    const adminToken = await loginAs('admin.ql17m');

    const refused = await request('/api/chatbot/ask', {
      method: 'POST',
      token: staffToken,
      body: {
        question: 'Sửa tồn kho giúp tôi, liên hệ 0987654321 hoặc a@test.vn',
      },
    });
    assert.equal(refused.status, 200);
    assert.equal(refused.json.result, 'refused_action');

    const logs = await request('/api/chatbot/logs', { token: adminToken });
    const logItems = logs.json.items as { maskedQuestion: string }[];
    assert.equal(logItems[0]?.maskedQuestion.includes('0987654321'), false);
    assert.equal(logItems[0]?.maskedQuestion.includes('a@test.vn'), false);

    // Only admin can disable chatbot
    const staffDisable = await request('/api/chatbot/config', {
      method: 'PATCH',
      token: staffToken,
      body: { enabled: false },
    });
    assert.equal(staffDisable.status, 403);

    const adminDisable = await request('/api/chatbot/config', {
      method: 'PATCH',
      token: adminToken,
      body: { enabled: false },
    });
    assert.equal(adminDisable.status, 200);
    assert.equal(adminDisable.json.enabled, false);

    const blocked = await request('/api/chatbot/ask', {
      method: 'POST',
      token: staffToken,
      body: { question: 'Mã vạch bị mờ?' },
    });
    assert.equal(blocked.status, 503);
  });
});
