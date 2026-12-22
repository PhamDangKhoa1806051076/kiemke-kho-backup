import React, { useState } from 'react';
import {
  Bell,
  Bot,
  Box,
  ClipboardList,
  Filter,
  History,
  LayoutGrid,
  LogOut,
  MapPin,
  Menu,
  ScanBarcode,
  Search,
  Send,
  Users,
  BarChart3,
  X,
} from 'lucide-react';
import { WebScreenId } from '../types';

interface AdminLayoutProps {
  activeScreen: WebScreenId;
  onNavigate: (screen: WebScreenId) => void;
  onLogout: () => void;
  chatbotEnabled: boolean;
  breadcrumb: string;
  userRoleDisplay?: 'manager' | 'admin';
  globalSearch: string;
  onGlobalSearchChange: (value: string) => void;
  children: React.ReactNode;
}

const NAV_ITEMS: {
  id: WebScreenId;
  label: string;
  icon: React.FC<{ className?: string }>;
  tag?: string;
}[] = [
  { id: 'W07', label: 'Tổng quan', icon: LayoutGrid },
  { id: 'sessions', label: 'Phiên kiểm kê', icon: ClipboardList },
  { id: 'W05', label: 'Đối chiếu & duyệt', icon: Filter },
  { id: 'W03', label: 'Danh mục hàng hóa', icon: Box },
  { id: 'W04', label: 'Vị trí kho', icon: MapPin },
  { id: 'W07', label: 'Báo cáo thống kê', icon: BarChart3 },
  { id: 'W08', label: 'Chatbot AI', icon: Bot },
  { id: 'W02', label: 'Người dùng & quyền', icon: Users },
  { id: 'audit', label: 'Nhật ký thao tác', icon: History },
];

export const AdminLayout: React.FC<AdminLayoutProps> = ({
  activeScreen,
  onNavigate,
  onLogout,
  chatbotEnabled,
  breadcrumb,
  userRoleDisplay = 'manager',
  globalSearch,
  onGlobalSearchChange,
  children,
}) => {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [chatOpen, setChatOpen] = useState(false);
  const [chatInput, setChatInput] = useState('');
  const [messages, setMessages] = useState<
    { from: 'user' | 'bot'; text: string }[]
  >([
    { from: 'user', text: 'Sửa tồn kho NU-AQ500 thành 240 giúp tôi' },
    {
      from: 'bot',
      text: 'Mình không thể chỉnh sửa tồn kho. Mọi điều chỉnh phải đi qua luồng “Duyệt điều chỉnh” trên Web.',
    },
  ]);

  const handleSendChat = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = chatInput.trim();
    if (!trimmed || !chatbotEnabled) return;

    const lower = trimmed.toLowerCase();
    let reply =
      'Theo SOP-KK-01: Bạn chọn phiên kiểm kê cần xử lý, đối chiếu chênh lệch (W05) và nhập lý do bắt buộc ≥ 20 ký tự khi duyệt điều chỉnh (W06).';
    if (lower.includes('sửa') || lower.includes('chỉnh') || lower.includes('xóa')) {
      reply =
        'Mình không thể trực tiếp thay đổi số liệu tồn kho. Vui lòng dùng tính năng Đối chiếu & duyệt (W05/W06) để lưu vết đầy đủ.';
    } else if (lower.includes('excel') || lower.includes('xuất')) {
      reply =
        'Bạn có thể tải file mẫu hoặc Import Excel tại mục Danh mục hàng hóa (W03), và xuất báo cáo kế toán – thuế ≤ 5 phút tại Dashboard báo cáo (W07).';
    }

    setMessages((prev) => [
      ...prev,
      { from: 'user', text: trimmed },
      { from: 'bot', text: reply },
    ]);
    setChatInput('');
  };

  const userProfile =
    userRoleDisplay === 'admin'
      ? { initial: 'Q', name: 'Quản trị viên', role: 'Quản trị hệ thống' }
      : { initial: 'B', name: 'Trần Thị Bình', role: 'Quản lý kho' };

  const sidebarContent = (
    <div className="flex h-full w-[248px] flex-col bg-white border-r border-[#e2e8f0]">
      <div className="flex items-center gap-2.5 px-5 pt-5 pb-4">
        <div className="flex size-9 items-center justify-center rounded-[10px] bg-[#0f766e] text-white shrink-0">
          <ScanBarcode className="size-5" />
        </div>
        <div className="min-w-0">
          <p className="text-[15px] font-bold text-[#0f172a] leading-tight truncate">
            Kiểm Kê Kho
          </p>
          <p className="text-xs text-[#475569] leading-tight mt-0.5 truncate">
            QL17-M · Quản trị
          </p>
        </div>
      </div>

      <nav className="flex-1 space-y-1 px-4 py-2 overflow-y-auto">
        {NAV_ITEMS.map((item, idx) => {
          const Icon = item.icon;
          // Distinguish Tổng quan vs Báo cáo thống kê visually while keeping W07 screen
          const isActive =
            idx === 0
              ? false
              : activeScreen === item.id;
          return (
            <button
              key={`${item.label}-${idx}`}
              type="button"
              onClick={() => {
                onNavigate(item.id);
                setMobileMenuOpen(false);
              }}
              className={`flex w-full items-center gap-3 rounded-[10px] px-3 py-2.5 text-left text-sm transition-colors ${
                isActive
                  ? 'bg-[#ccfbf1] font-semibold text-[#0f766e]'
                  : 'font-medium text-[#475569] hover:bg-[#f1f5f9] hover:text-[#0f172a]'
              }`}
            >
              <Icon className="size-5 shrink-0" />
              <span className="truncate">{item.label}</span>
            </button>
          );
        })}
      </nav>

      <div className="p-4">
        <div className="flex items-center gap-2.5 rounded-[12px] border border-[#e2e8f0] bg-[#f8fafc] p-3">
          <div className="flex size-9 items-center justify-center rounded-full bg-[#ccfbf1] text-sm font-bold text-[#0f766e] shrink-0">
            {userProfile.initial}
          </div>
          <div className="min-w-0 flex-1">
            <p className="text-[13px] font-semibold text-[#0f172a] truncate">
              {userProfile.name}
            </p>
            <p className="text-xs text-[#475569] truncate">
              {userProfile.role}
            </p>
          </div>
          <button
            type="button"
            onClick={onLogout}
            title="Đăng xuất (W01)"
            className="rounded-lg p-1.5 text-[#475569] hover:bg-[#e2e8f0] hover:text-[#dc2626] transition-colors"
          >
            <LogOut className="size-[18px]" />
          </button>
        </div>
      </div>
    </div>
  );

  return (
    <div className="flex min-h-screen bg-[#f1f5f9] text-[#0f172a]">
      {/* Desktop Sidebar */}
      <aside className="hidden lg:block lg:shrink-0">{sidebarContent}</aside>

      {/* Mobile / Tablet Drawer Sidebar */}
      {mobileMenuOpen && (
        <div className="fixed inset-0 z-50 flex lg:hidden">
          <div
            className="fixed inset-0 bg-black/40"
            onClick={() => setMobileMenuOpen(false)}
          />
          <div className="relative z-10 h-full">{sidebarContent}</div>
        </div>
      )}

      {/* Main Content Area */}
      <div className="flex flex-1 flex-col min-w-0">
        {/* Topbar */}
        <header className="sticky top-0 z-30 flex h-16 items-center justify-between gap-4 border-b border-[#e2e8f0] bg-white px-4 lg:px-6">
          <div className="flex items-center gap-3 min-w-0">
            <button
              type="button"
              onClick={() => setMobileMenuOpen(true)}
              className="rounded-lg border border-[#e2e8f0] p-2 text-[#475569] hover:bg-[#f1f5f9] lg:hidden"
              aria-label="Mở menu"
            >
              <Menu className="size-5" />
            </button>
            <p className="text-[13px] font-medium text-[#475569] truncate">
              {breadcrumb}
            </p>
          </div>

          <div className="flex items-center gap-3">
            <div className="hidden sm:flex h-10 w-[260px] lg:w-[280px] items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-[#f8fafc] px-3 focus-within:border-[#0f766e] focus-within:bg-white">
              <Search className="size-[18px] text-[#94a3b8] shrink-0" />
              <input
                type="text"
                value={globalSearch}
                onChange={(e) => onGlobalSearchChange(e.target.value)}
                placeholder="Tìm SKU, phiên, người dùng…"
                className="w-full bg-transparent text-[13px] text-[#0f172a] placeholder:text-[#94a3b8] focus:outline-none"
              />
            </div>

            <button
              type="button"
              onClick={() => setChatOpen((v) => !v)}
              title="Trợ lý AI · Web quản trị"
              className={`flex h-10 items-center gap-1.5 rounded-[10px] border px-3 text-xs font-semibold transition-colors ${
                chatbotEnabled
                  ? 'border-[#e2e8f0] bg-[#ede9fe] text-[#7c3aed] hover:bg-[#ddd6fe]'
                  : 'border-[#e2e8f0] bg-[#f1f5f9] text-[#64748b]'
              }`}
            >
              <Bot className="size-4" />
              <span className="hidden md:inline">Trợ lý AI</span>
            </button>

            <button
              type="button"
              onClick={() => onNavigate('audit')}
              title="Thông báo & Nhật ký"
              className="relative flex size-10 items-center justify-center rounded-[10px] border border-[#e2e8f0] bg-white text-[#475569] hover:bg-[#f1f5f9]"
            >
              <Bell className="size-5" />
              <span className="absolute top-2 right-2 size-2 rounded-full bg-[#dc2626]" />
            </button>
          </div>
        </header>

        {/* Screen Quick Switcher Bar for Figma MVP review */}
        <div className="border-b border-[#e2e8f0] bg-[#f8fafc] px-4 lg:px-6 py-2 flex items-center gap-2 overflow-x-auto text-xs">
          <span className="font-semibold text-[#475569] shrink-0">
            Figma MVP:
          </span>
          {(
            [
              ['W01', 'W01 · Đăng nhập'],
              ['W02', 'W02 · Người dùng & quyền'],
              ['W03', 'W03 · Hàng hóa & Excel'],
              ['W04', 'W04 · Vị trí kho'],
              ['W05', 'W05 · Đối chiếu (W06 Duyệt)'],
              ['W07', 'W07 · Báo cáo & Excel'],
              ['W08', 'W08 · Chatbot AI'],
            ] as [WebScreenId, string][]
          ).map(([id, label]) => (
            <button
              key={id}
              type="button"
              onClick={() => onNavigate(id)}
              className={`shrink-0 rounded-full px-3 py-1 font-medium transition-colors ${
                activeScreen === id
                  ? 'bg-[#0f766e] text-white'
                  : 'bg-white border border-[#e2e8f0] text-[#475569] hover:text-[#0f172a]'
              }`}
            >
              {label}
            </button>
          ))}
        </div>

        {/* Page Body */}
        <main className="flex-1 p-4 lg:p-6">{children}</main>
      </div>

      {/* Floating Chat Widget (Web) from W08 Figma */}
      {chatOpen && (
        <div className="fixed bottom-5 right-5 z-40 w-[340px] max-w-[calc(100vw-2rem)] overflow-hidden rounded-[16px] border border-[#e2e8f0] bg-white shadow-xl">
          <div className="flex items-center justify-between bg-[#0f766e] px-3.5 py-3 text-white">
            <div className="flex items-center gap-2.5">
              <div className="flex size-8 items-center justify-center rounded-full bg-white/15">
                <Bot className="size-[18px]" />
              </div>
              <div>
                <p className="text-[13px] font-semibold leading-tight">
                  Trợ lý AI · Web quản trị
                </p>
                <p className="text-[11px] text-[#ccfbf1] leading-tight mt-0.5">
                  {chatbotEnabled ? '● Trực tuyến 24/7' : '● Trợ lý tạm ngưng'}
                </p>
              </div>
            </div>
            <button
              type="button"
              onClick={() => setChatOpen(false)}
              className="rounded-lg p-1 hover:bg-white/15"
            >
              <X className="size-[18px]" />
            </button>
          </div>

          <div className="h-[190px] space-y-2.5 overflow-y-auto bg-[#f8fafc] p-3 text-xs">
            {!chatbotEnabled ? (
              <div className="rounded-[12px] border border-[#fde68a] bg-[#fef3c7] p-3 text-[#92400e]">
                Trợ lý tạm ngưng theo cấu hình quản trị viên (W08).
              </div>
            ) : (
              messages.map((m, i) => (
                <div
                  key={i}
                  className={`flex ${m.from === 'user' ? 'justify-end' : 'justify-start'}`}
                >
                  <div
                    className={`max-w-[250px] rounded-[12px] px-3 py-2 leading-relaxed ${
                      m.from === 'user'
                        ? 'bg-[#0f766e] text-white'
                        : 'border border-[#e2e8f0] bg-white text-[#0f172a]'
                    }`}
                  >
                    {m.text}
                  </div>
                </div>
              ))
            )}
          </div>

          <form
            onSubmit={handleSendChat}
            className="flex items-center gap-2 border-t border-[#e2e8f0] bg-white p-2.5"
          >
            <input
              type="text"
              value={chatInput}
              disabled={!chatbotEnabled}
              onChange={(e) => setChatInput(e.target.value)}
              placeholder={
                chatbotEnabled
                  ? 'Hỏi về quy trình kiểm kê…'
                  : 'Chatbot đang tạm ngưng'
              }
              className="h-9 flex-1 rounded-[10px] border border-[#e2e8f0] bg-[#f8fafc] px-3 text-xs text-[#0f172a] placeholder:text-[#94a3b8] focus:border-[#0f766e] focus:bg-white focus:outline-none disabled:opacity-50"
            />
            <button
              type="submit"
              disabled={!chatbotEnabled}
              className="flex size-9 items-center justify-center rounded-[10px] bg-[#0f766e] text-white hover:bg-[#115e59] disabled:opacity-40"
            >
              <Send className="size-4" />
            </button>
          </form>
        </div>
      )}
    </div>
  );
};
