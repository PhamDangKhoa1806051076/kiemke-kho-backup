import React, { Suspense, lazy, useCallback, useState } from 'react';
import { AdminLayout } from './components/AdminLayout';
import { ErrorBoundary } from './components/ErrorBoundary';
import { LoginPage } from './pages/LoginPage';
import { WebScreenId } from './types';

// Lazy-load admin screens so initial app entry stays lightweight and jank-free.
const UsersPermissionsPage = lazy(() =>
  import('./pages/UsersPermissionsPage').then((m) => ({
    default: m.UsersPermissionsPage,
  })),
);
const CatalogPage = lazy(() =>
  import('./pages/CatalogPage').then((m) => ({ default: m.CatalogPage })),
);
const LocationsPage = lazy(() =>
  import('./pages/LocationsPage').then((m) => ({ default: m.LocationsPage })),
);
const ReconciliationPage = lazy(() =>
  import('./pages/ReconciliationPage').then((m) => ({
    default: m.ReconciliationPage,
  })),
);
const DashboardReportPage = lazy(() =>
  import('./pages/DashboardReportPage').then((m) => ({
    default: m.DashboardReportPage,
  })),
);
const ChatbotAdminPage = lazy(() =>
  import('./pages/ChatbotAdminPage').then((m) => ({
    default: m.ChatbotAdminPage,
  })),
);
const AuditLogPage = lazy(() =>
  import('./pages/AuditLogPage').then((m) => ({ default: m.AuditLogPage })),
);

const BREADCRUMB_MAP: Record<WebScreenId, string> = {
  W01: 'Đăng nhập',
  W02: 'Quản trị hệ thống / Người dùng & phân quyền',
  W03: 'Danh mục / Hàng hóa',
  W04: 'Danh mục / Vị trí kho',
  W05: 'Phiên kiểm kê / PKK-2026-1215 / Đối chiếu chênh lệch',
  W07: 'Báo cáo / Dashboard',
  W08: 'Hệ thống / Chatbot AI',
  sessions: 'Phiên kiểm kê / PKK-2026-1215',
  audit: 'Hệ thống / Nhật ký thao tác',
};

const PageLoader: React.FC = () => (
  <div className="flex min-h-[260px] items-center justify-center rounded-[16px] border border-[#e2e8f0] bg-white">
    <div className="flex items-center gap-3 text-sm font-medium text-[#475569]">
      <span className="size-4 animate-spin rounded-full border-2 border-[#0f766e] border-t-transparent" />
      Đang tải màn hình…
    </div>
  </div>
);

export const App: React.FC = () => {
  const [screen, setScreen] = useState<WebScreenId>('W01');
  const [roleDisplay, setRoleDisplay] = useState<'manager' | 'admin'>(
    'manager',
  );
  const [chatbotEnabled, setChatbotEnabled] = useState(true);
  const [globalSearch, setGlobalSearch] = useState('');

  const handleLogin = useCallback((role: 'manager' | 'admin') => {
    setRoleDisplay(role);
    setScreen(role === 'admin' ? 'W02' : 'W07');
  }, []);

  const handleLogout = useCallback(() => {
    setScreen('W01');
  }, []);

  const handleNavigate = useCallback((target: WebScreenId) => {
    setScreen(target);
  }, []);

  const handleToggleChatbot = useCallback((enabled: boolean) => {
    setChatbotEnabled(enabled);
  }, []);

  if (screen === 'W01') {
    return <LoginPage onLogin={handleLogin} />;
  }

  return (
    <AdminLayout
      activeScreen={screen}
      onNavigate={handleNavigate}
      onLogout={handleLogout}
      chatbotEnabled={chatbotEnabled}
      breadcrumb={BREADCRUMB_MAP[screen]}
      userRoleDisplay={
        screen === 'W02' || screen === 'W08' ? 'admin' : roleDisplay
      }
      globalSearch={globalSearch}
      onGlobalSearchChange={setGlobalSearch}
    >
      <ErrorBoundary>
        <Suspense fallback={<PageLoader />}>
          {screen === 'W02' && (
            <UsersPermissionsPage onNavigate={handleNavigate} />
          )}
          {screen === 'W03' && <CatalogPage />}
          {screen === 'W04' && <LocationsPage />}
          {(screen === 'W05' || screen === 'sessions') && (
            <ReconciliationPage defaultOpenApprovalModal={false} />
          )}
          {screen === 'W07' && <DashboardReportPage />}
          {screen === 'W08' && (
            <ChatbotAdminPage
              chatbotEnabled={chatbotEnabled}
              onToggleChatbot={handleToggleChatbot}
            />
          )}
          {screen === 'audit' && <AuditLogPage />}
        </Suspense>
      </ErrorBoundary>
    </AdminLayout>
  );
};

export default App;
