import {
  AUDIT_LOGS,
  CHATBOT_LOGS,
  INITIAL_PERMISSIONS,
  INITIAL_PRODUCTS,
  INITIAL_RECONCILIATION,
  INITIAL_SHELVES,
  INITIAL_USERS,
  RAG_DOCUMENTS,
  WAREHOUSE_ZONES,
} from '../data/mockData';
import {
  AuditLogEntry,
  ChatbotLogItem,
  PermissionRow,
  ProductItem,
  RagDocument,
  ReconciliationItem,
  ShelfItem,
  UserAccount,
  WarehouseZone,
} from '../types';

/** Dependency Inversion contract for Web Admin data providers. */
export interface AdminDataService {
  getUsers(): Promise<UserAccount[]>;
  getPermissions(): Promise<PermissionRow[]>;
  getProducts(): Promise<ProductItem[]>;
  getZones(): Promise<WarehouseZone[]>;
  getShelves(): Promise<ShelfItem[]>;
  getReconciliation(): Promise<ReconciliationItem[]>;
  getChatbotLogs(): Promise<ChatbotLogItem[]>;
  getRagDocuments(): Promise<RagDocument[]>;
  getAuditLogs(): Promise<AuditLogEntry[]>;
}

export class MockAdminDataService implements AdminDataService {
  async getUsers(): Promise<UserAccount[]> {
    return INITIAL_USERS;
  }

  async getPermissions(): Promise<PermissionRow[]> {
    return INITIAL_PERMISSIONS;
  }

  async getProducts(): Promise<ProductItem[]> {
    return INITIAL_PRODUCTS;
  }

  async getZones(): Promise<WarehouseZone[]> {
    return WAREHOUSE_ZONES;
  }

  async getShelves(): Promise<ShelfItem[]> {
    return INITIAL_SHELVES;
  }

  async getReconciliation(): Promise<ReconciliationItem[]> {
    return INITIAL_RECONCILIATION;
  }

  async getChatbotLogs(): Promise<ChatbotLogItem[]> {
    return CHATBOT_LOGS;
  }

  async getRagDocuments(): Promise<RagDocument[]> {
    return RAG_DOCUMENTS;
  }

  async getAuditLogs(): Promise<AuditLogEntry[]> {
    return AUDIT_LOGS;
  }
}

export const defaultAdminDataService: AdminDataService =
  new MockAdminDataService();
