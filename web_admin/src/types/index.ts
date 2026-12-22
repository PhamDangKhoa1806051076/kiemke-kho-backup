export type WebScreenId =
  | 'W01'
  | 'W02'
  | 'W03'
  | 'W04'
  | 'W05'
  | 'W07'
  | 'W08'
  | 'sessions'
  | 'audit';

export type UserRole = 'Nhân viên kho' | 'Quản lý kho' | 'Chủ shop' | 'Quản trị HT';
export type UserStatus = 'Hoạt động' | 'Tạm khóa' | 'Chờ kích hoạt';

export interface UserAccount {
  id: string;
  initial: string;
  avatarBg: string;
  avatarText: string;
  fullName: string;
  username: string;
  role: UserRole;
  status: UserStatus;
  lastLogin: string;
}

export interface PermissionRow {
  id: string;
  label: string;
  staff: boolean;
  manager: boolean;
  admin: boolean;
}

export type BarcodeType = 'EAN-13' | 'Code 128' | 'QR';

export interface ProductItem {
  id: string;
  sku: string;
  name: string;
  barcode: string;
  barcodeType: BarcodeType;
  unit: string;
  bookQty: number;
  location: string;
  category: string;
  zone: string;
}

export type ShelfStatus = 'Đã kiểm' | 'Đang kiểm' | 'Chưa kiểm';

export interface ShelfItem {
  id: string;
  code: string;
  zoneId: string;
  zoneName: string;
  status: ShelfStatus;
  layers: number;
  slotsPerLayer: number;
  skuCount: number;
  description: string;
  qrCode: string;
  slotStates: ('done' | 'active' | 'pending')[];
}

export interface WarehouseZone {
  id: string;
  name: string;
  shelfCount: number;
  shelves: { code: string; slotCount: number }[];
}

export type DiscrepancyType = 'Khớp' | 'Thừa' | 'Thiếu';

export interface ReconciliationItem {
  id: string;
  sku: string;
  name: string;
  location: string;
  bookQty: number;
  actualQty: number;
  diffQty: number;
  diffValue: number;
  type: DiscrepancyType;
  checker: string;
  selected: boolean;
}

export interface ChatbotLogItem {
  id: string;
  time: string;
  userMasked: string;
  question: string;
  result: 'Đã trả lời' | 'Ngoài phạm vi' | 'Từ chối thao tác';
  latency: string;
}

export interface RagDocument {
  id: string;
  title: string;
  version: string;
}

export interface AuditLogEntry {
  id: string;
  time: string;
  actor: string;
  role: string;
  action: string;
  target: string;
  detail: string;
}
