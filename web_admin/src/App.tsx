import React, { useState } from 'react';
import { AdminLayout } from './components/AdminLayout';
import { AuditLogPage } from './pages/AuditLogPage';
import { CatalogPage } from './pages/CatalogPage';
import { ChatbotAdminPage } from './pages/ChatbotAdminPage';
import { DashboardReportPage } from './pages/DashboardReportPage';
import { LocationsPage } from './pages/LocationsPage';
import { LoginPage } from './pages/LoginPage';
import { ReconciliationPage } from './pages/ReconciliationPage';
import { UsersPermissionsPage } from './pages/UsersPermissionsPage';
import { WebScreenId } from './types';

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

export const App: React.FC = () => {
  const [screen, setScreen] = useState<WebScreenId>('W01');
  const [roleDisplay, setRoleDisplay] = useState<'manager' | 'admin'>(
    'manager',
  );
  const [chatbotEnabled, setChatbotEnabled] = useState(true);
  const [globalSearch, setGlobalSearch] = useState('');

  if (screen === 'W01') {
    return (
      <LoginPage
        onLogin={(role) => {
          setRoleDisplay(role);
          setScreen(role === 'admin' ? 'W02' : 'W07');
        }}
      />
    );
  }

  return (
    <AdminLayout
      activeScreen={screen}
      onNavigate={setScreen}
      onLogout={() => setScreen('W01')}
      chatbotEnabled={chatbotEnabled}
      breadcrumb={BREADCRUMB_MAP[screen]}
      userRoleDisplay={
        screen === 'W02' || screen === 'W08' ? 'admin' : roleDisplay
      }
      globalSearch={globalSearch}
      onGlobalSearchChange={setGlobalSearch}
    >
      {screen === 'W02' && <UsersPermissionsPage onNavigate={setScreen} />}
      {screen === 'W03' && <CatalogPage />}
      {screen === 'W04' && <LocationsPage />}
      {(screen === 'W05' || screen === 'sessions') && (
        <ReconciliationPage defaultOpenApprovalModal={false} />
      )}
      {screen === 'W07' && <DashboardReportPage />}
      {screen === 'W08' && (
        <ChatbotAdminPage
          chatbotEnabled={chatbotEnabled}
          onToggleChatbot={setChatbotEnabled}
        />
      )}
      {screen === 'audit' && <AuditLogPage />}
    </AdminLayout>
  );
};

export default App;
