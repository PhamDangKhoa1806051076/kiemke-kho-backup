import {
  AuditLogEntity,
  ChatbotConfigEntity,
  ChatbotLogEntity,
  ProductEntity,
  ScanRecordEntity,
  SessionEntity,
  UserEntity,
} from './entities.js';

/** DIP storage interface so in-memory can be swapped with PostgreSQL/SQLite without touching services. */
export interface StocktakingStore {
  // Users
  findUserByUsername(username: string): UserEntity | undefined;
  findUserById(id: string): UserEntity | undefined;
  listUsers(): UserEntity[];
  updateUserLastLogin(id: string, isoTime: string): void;

  // Products
  listProducts(): ProductEntity[];
  findProductBySku(sku: string): ProductEntity | undefined;
  findProductByBarcode(barcode: string): ProductEntity | undefined;
  saveProduct(product: ProductEntity): void;

  // Sessions & Scans
  listSessions(): SessionEntity[];
  findSessionById(id: string): SessionEntity | undefined;
  saveSession(session: SessionEntity): void;

  listScansBySession(sessionId: string): ScanRecordEntity[];
  findScanBySessionAndSku(sessionId: string, sku: string): ScanRecordEntity | undefined;
  findScanByClientRecordId(clientRecordId: string): ScanRecordEntity | undefined;
  saveScan(record: ScanRecordEntity): void;

  // Immutable Audit Logs
  appendAuditLog(entry: AuditLogEntity): void;
  listAuditLogs(): AuditLogEntity[];

  // Chatbot Config & Logs
  getChatbotConfig(): ChatbotConfigEntity;
  updateChatbotConfig(patch: Partial<ChatbotConfigEntity>): ChatbotConfigEntity;
  appendChatbotLog(entry: ChatbotLogEntity): void;
  listChatbotLogs(): ChatbotLogEntity[];
}
