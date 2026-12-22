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

/** REST implementation targeting QL17-M vision-4 backend with clean fallback support. */
export class HttpAdminDataService implements AdminDataService {
  private readonly fallback = new MockAdminDataService();

  constructor(
    private readonly baseUrl: string,
    private readonly getToken?: () => string | null,
  ) {}

  private async getJson<T>(path: string): Promise<T | null> {
    try {
      const token = this.getToken?.();
      const headers: Record<string, string> = {};
      if (token) headers.Authorization = `Bearer ${token}`;
      const res = await fetch(`${this.baseUrl}${path}`, { headers });
      if (!res.ok) return null;
      return (await res.json()) as T;
    } catch {
      return null;
    }
  }

  async getUsers(): Promise<UserAccount[]> {
    return this.fallback.getUsers();
  }

  async getPermissions(): Promise<PermissionRow[]> {
    return this.fallback.getPermissions();
  }

  async getProducts(): Promise<ProductItem[]> {
    const res = await this.getJson<{ items?: ProductItem[] }>('/api/products');
    return res?.items?.length ? res.items : this.fallback.getProducts();
  }

  async getZones(): Promise<WarehouseZone[]> {
    return this.fallback.getZones();
  }

  async getShelves(): Promise<ShelfItem[]> {
    return this.fallback.getShelves();
  }

  async getReconciliation(): Promise<ReconciliationItem[]> {
    return this.fallback.getReconciliation();
  }

  async getChatbotLogs(): Promise<ChatbotLogItem[]> {
    return this.fallback.getChatbotLogs();
  }

  async getRagDocuments(): Promise<RagDocument[]> {
    return this.fallback.getRagDocuments();
  }

  async getAuditLogs(): Promise<AuditLogEntry[]> {
    return this.fallback.getAuditLogs();
  }
}

export const defaultAdminDataService: AdminDataService =
  new MockAdminDataService();
