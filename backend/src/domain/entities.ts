export type UserRole = 'staff' | 'manager' | 'admin';

export interface UserEntity {
  id: string;
  username: string;
  fullName: string;
  role: UserRole;
  active: boolean;
  passwordHash: string;
  lastLoginAt: string | null;
}

export type PublicUser = Omit<UserEntity, 'passwordHash'>;

export type BarcodeType = 'EAN-13' | 'Code 128' | 'QR';

export interface ProductEntity {
  id: string;
  sku: string;
  name: string;
  barcode: string;
  barcodeType: BarcodeType;
  unit: string;
  bookQty: number;
  unitPrice: number;
  location: string;
  category: string;
  zone: string;
}

export type SessionStatus = 'draft' | 'in_progress' | 'pending_approval' | 'completed' | 'cancelled';

export interface SessionEntity {
  id: string;
  code: string;
  title: string;
  zone: string;
  status: SessionStatus;
  deadline: string;
  totalSkuCount: number;
  assignedUserIds: string[];
}

export interface ScanRecordEntity {
  id: string;
  clientRecordId?: string;
  sessionId: string;
  sku: string;
  location: string;
  actualQty: number;
  defective: boolean;
  scannedBy: string;
  scannedAt: string;
}

export type DiscrepancyType = 'match' | 'surplus' | 'deficit';

export interface ReconciliationLine {
  sku: string;
  productName: string;
  location: string;
  bookQty: number;
  actualQty: number;
  diffQty: number;
  diffValue: number;
  type: DiscrepancyType;
  checkedBy: string;
}

export interface AuditLogEntity {
  id: string;
  timestamp: string;
  actorId: string;
  actorName: string;
  role: UserRole;
  action: string;
  target: string;
  detail: string;
}

export type ChatbotResult = 'answered' | 'out_of_scope' | 'refused_action' | 'disabled';

export interface ChatbotLogEntity {
  id: string;
  timestamp: string;
  maskedUser: string;
  maskedQuestion: string;
  result: ChatbotResult;
  latencyMs: number;
}

export interface ChatbotConfigEntity {
  enabled: boolean;
  autoShutoffOnBudget: boolean;
  monthlySpentVnd: number;
  monthlyBudgetVnd: number;
}
