# QL17-M Backend API (`backend/`)

REST API nhẹ, không phụ thuộc package runtime bên ngoài (Node.js 22 + TypeScript), áp dụng kiến trúc **SOLID / Clean Architecture** cho dự án **QL17-M – Kiểm Kê Kho**.

## Cấu trúc thư mục
- `src/domain/`: Entities, Domain Errors và Interface Repository (`StocktakingStore` — DIP).
- `src/infrastructure/`:
  - `inMemoryStore.ts`: Kho dữ liệu in-memory đánh chỉ mục `Map` O(1) theo `SKU`, `barcode`, `sessionId`, `clientRecordId`.
  - `security.ts`: Băm mật khẩu (`scrypt` + `timingSafeEqual`), ký/xác thực token HMAC-SHA256 và che dữ liệu cá nhân (`maskPii`).
- `src/services/`: `AuthService`, `CatalogService`, `StocktakingService`, `ChatbotService` (tách rõ SRP).
- `src/http/router.ts`: Router HTTP kèm CORS, security headers, giới hạn payload 1 MB và chuẩn hóa mã lỗi.
- `test/backend.test.ts`: Bộ unit & integration test đầy đủ bằng `node:test`.

## Endpoints chính
- `GET /api/health`
- `POST /api/auth/login`
- `GET /api/users`
- `GET /api/products` · `GET /api/products/lookup/:code` · `POST /api/products`
- `GET /api/sessions` · `POST /api/sessions/:id/scans` · `POST /api/sessions/:id/sync`
- `GET /api/sessions/:id/reconciliation` · `POST /api/sessions/:id/approve`
- `GET /api/audit-logs`
- `GET /api/chatbot/config` · `PATCH /api/chatbot/config` · `POST /api/chatbot/ask` · `GET /api/chatbot/logs`

## Chạy và kiểm thử
```bash
npm install
npm run build
npm test
npm start
```
