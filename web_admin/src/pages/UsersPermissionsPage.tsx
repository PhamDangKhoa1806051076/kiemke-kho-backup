import React, { useMemo, useState } from 'react';
import { Check, History, MoreHorizontal, Plus, Search, X } from 'lucide-react';
import { Badge, BadgeTone } from '../components/Badge';
import { INITIAL_PERMISSIONS, INITIAL_USERS } from '../data/mockData';
import { PermissionRow, UserAccount, UserRole, UserStatus, WebScreenId } from '../types';

interface UsersPermissionsPageProps {
  onNavigate: (screen: WebScreenId) => void;
}

type RoleFilter = 'all' | 'staff' | 'manager' | 'admin';

export const UsersPermissionsPage: React.FC<UsersPermissionsPageProps> = ({
  onNavigate,
}) => {
  const [users, setUsers] = useState<UserAccount[]>(INITIAL_USERS);
  const [permissions, setPermissions] = useState<PermissionRow[]>(INITIAL_PERMISSIONS);
  const [roleFilter, setRoleFilter] = useState<RoleFilter>('all');
  const [search, setSearch] = useState('');
  const [addModalOpen, setAddModalOpen] = useState(false);
  const [toast, setToast] = useState<string | null>(null);

  // Add user form state
  const [newName, setNewName] = useState('');
  const [newUsername, setNewUsername] = useState('');
  const [newRole, setNewRole] = useState<UserRole>('Nhân viên kho');

  const filteredUsers = useMemo(() => {
    return users.filter((u) => {
      if (roleFilter === 'staff' && u.role !== 'Nhân viên kho') return false;
      if (
        roleFilter === 'manager' &&
        u.role !== 'Quản lý kho' &&
        u.role !== 'Chủ shop'
      )
        return false;
      if (roleFilter === 'admin' && u.role !== 'Quản trị HT') return false;

      if (search.trim()) {
        const q = search.toLowerCase();
        return (
          u.fullName.toLowerCase().includes(q) ||
          u.username.toLowerCase().includes(q) ||
          u.role.toLowerCase().includes(q)
        );
      }
      return true;
    });
  }, [users, roleFilter, search]);

  const roleBadgeTone = (role: UserRole): BadgeTone => {
    switch (role) {
      case 'Nhân viên kho':
        return 'teal';
      case 'Quản lý kho':
        return 'blue';
      case 'Chủ shop':
        return 'purple';
      case 'Quản trị HT':
        return 'slate';
    }
  };

  const statusBadgeTone = (status: UserStatus): BadgeTone => {
    switch (status) {
      case 'Hoạt động':
        return 'green';
      case 'Tạm khóa':
        return 'red';
      case 'Chờ kích hoạt':
        return 'amber';
    }
  };

  const togglePermission = (
    id: string,
    col: 'staff' | 'manager' | 'admin',
  ) => {
    setPermissions((prev) =>
      prev.map((p) => (p.id === id ? { ...p, [col]: !p[col] } : p)),
    );
  };

  const handleSavePermissions = () => {
    setToast('Đã lưu thay đổi phân quyền & ghi vào nhật ký thao tác.');
    setTimeout(() => setToast(null), 3500);
  };

  const handleCreateUser = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newName.trim() || !newUsername.trim()) return;
    const initial = newName.trim().charAt(0).toUpperCase();
    const created: UserAccount = {
      id: `u-${Date.now()}`,
      initial,
      avatarBg: 'bg-[#ccfbf1]',
      avatarText: 'text-[#0f766e]',
      fullName: newName.trim(),
      username: newUsername.trim(),
      role: newRole,
      status: 'Chờ kích hoạt',
      lastLogin: '—',
    };
    setUsers((prev) => [created, ...prev]);
    setNewName('');
    setNewUsername('');
    setAddModalOpen(false);
    setToast(`Đã tạo tài khoản ${created.username} (Chờ kích hoạt).`);
    setTimeout(() => setToast(null), 3500);
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-[24px] font-bold text-[#0f172a]">
            Người dùng & phân quyền
          </h1>
          <p className="mt-1 text-sm text-[#475569]">
            Quản lý tài khoản, vai trò và quyền truy cập theo chức năng
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-3">
          <button
            type="button"
            onClick={() => onNavigate('audit')}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
          >
            <History className="size-[18px] text-[#475569]" />
            Nhật ký thao tác
          </button>
          <button
            type="button"
            onClick={() => setAddModalOpen(true)}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            <Plus className="size-[18px]" />
            Thêm người dùng
          </button>
        </div>
      </div>

      {toast && (
        <div className="rounded-[12px] border border-[#bbf7d0] bg-[#dcfce7] px-4 py-2.5 text-sm font-medium text-[#16a34a]">
          {toast}
        </div>
      )}

      {/* Main 12-col split: Users table (8 cols) + Permission Matrix (4 cols) */}
      <div className="grid grid-cols-1 gap-5 xl:grid-cols-12">
        {/* Left: Users Table */}
        <div className="xl:col-span-8 space-y-4">
          {/* Filter Tabs & Search */}
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div className="flex flex-wrap items-center gap-2">
              {[
                { id: 'all' as const, label: 'Tất cả (12)' },
                { id: 'staff' as const, label: 'Nhân viên kho (8)' },
                { id: 'manager' as const, label: 'Quản lý / Chủ shop (3)' },
                { id: 'admin' as const, label: 'Quản trị (1)' },
              ].map((tab) => (
                <button
                  key={tab.id}
                  type="button"
                  onClick={() => setRoleFilter(tab.id)}
                  className={`h-9 rounded-full px-3.5 text-[13px] font-medium transition-colors ${
                    roleFilter === tab.id
                      ? 'bg-[#0f766e] text-white'
                      : 'border border-[#e2e8f0] bg-white text-[#475569] hover:text-[#0f172a]'
                  }`}
                >
                  {tab.label}
                </button>
              ))}
            </div>

            <div className="flex h-9 w-full sm:w-[240px] items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-3">
              <Search className="size-4 text-[#94a3b8] shrink-0" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Tìm người dùng"
                className="w-full bg-transparent text-sm text-[#0f172a] placeholder:text-[#94a3b8] focus:outline-none"
              />
            </div>
          </div>

          {/* Table Card */}
          <div className="overflow-x-auto rounded-[16px] border border-[#e2e8f0] bg-white">
            <table className="w-full min-w-[680px] text-left text-sm">
              <thead className="border-b border-[#e2e8f0] bg-[#f8fafc] text-xs font-semibold uppercase text-[#475569]">
                <tr>
                  <th className="px-4 py-3">Họ tên</th>
                  <th className="px-4 py-3">Tên đăng nhập</th>
                  <th className="px-4 py-3">Vai trò</th>
                  <th className="px-4 py-3">Trạng thái</th>
                  <th className="px-4 py-3">Đăng nhập cuối</th>
                  <th className="px-4 py-3 text-right" />
                </tr>
              </thead>
              <tbody className="divide-y divide-[#e2e8f0]">
                {filteredUsers.map((user) => (
                  <tr key={user.id} className="hover:bg-[#f8fafc]">
                    <td className="px-4 py-3">
                      <div className="flex items-center gap-2.5">
                        <div
                          className={`flex size-8 items-center justify-center rounded-full text-xs font-bold ${user.avatarBg} ${user.avatarText}`}
                        >
                          {user.initial}
                        </div>
                        <span className="font-medium text-[#0f172a]">
                          {user.fullName}
                        </span>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-[#475569] font-mono text-[13px]">
                      {user.username}
                    </td>
                    <td className="px-4 py-3">
                      <Badge tone={roleBadgeTone(user.role)}>{user.role}</Badge>
                    </td>
                    <td className="px-4 py-3">
                      <Badge tone={statusBadgeTone(user.status)}>
                        {user.status}
                      </Badge>
                    </td>
                    <td className="px-4 py-3 text-[#475569] text-[13px]">
                      {user.lastLogin}
                    </td>
                    <td className="px-4 py-3 text-right">
                      <button
                        type="button"
                        onClick={() =>
                          setUsers((prev) =>
                            prev.map((item) =>
                              item.id === user.id
                                ? {
                                    ...item,
                                    status:
                                      item.status === 'Hoạt động'
                                        ? 'Tạm khóa'
                                        : 'Hoạt động',
                                  }
                                : item,
                            ),
                          )
                        }
                        title="Đổi trạng thái hoạt động/tạm khóa"
                        className="rounded-lg p-1.5 text-[#475569] hover:bg-[#f1f5f9]"
                      >
                        <MoreHorizontal className="size-[18px]" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          <div className="flex items-center justify-between text-sm text-[#475569]">
            <span>Hiển thị 1–{filteredUsers.length} / 12 người dùng</span>
            <div className="flex items-center gap-1.5">
              {['‹', '1', '2', '›'].map((label, i) => (
                <button
                  key={i}
                  type="button"
                  className={`flex size-8 items-center justify-center rounded-lg border text-sm font-medium ${
                    label === '1'
                      ? 'border-[#0f766e] bg-[#0f766e] text-white'
                      : 'border-[#e2e8f0] bg-white text-[#475569] hover:bg-[#f8fafc]'
                  }`}
                >
                  {label}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Right: Permission Matrix Card */}
        <div className="xl:col-span-4">
          <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-5">
            <div className="flex items-center justify-between gap-2">
              <h2 className="text-base font-bold text-[#0f172a]">
                Ma trận phân quyền
              </h2>
              <Badge tone="teal">3 vai trò</Badge>
            </div>

            <div className="mt-4 border-b border-[#e2e8f0] pb-2.5 grid grid-cols-[1fr_54px_54px_54px] items-center text-[11px] font-semibold uppercase text-[#475569]">
              <span>Chức năng</span>
              <span className="text-center">NV kho</span>
              <span className="text-center">Quản lý</span>
              <span className="text-center">Quản trị</span>
            </div>

            <div className="divide-y divide-[#f1f5f9]">
              {permissions.map((row) => (
                <div
                  key={row.id}
                  className="grid grid-cols-[1fr_54px_54px_54px] items-center py-3 text-[13px]"
                >
                  <span className="pr-2 font-medium text-[#0f172a]">
                    {row.label}
                  </span>
                  {(['staff', 'manager', 'admin'] as const).map((col) => {
                    const checked = row[col];
                    return (
                      <div key={col} className="flex justify-center">
                        <button
                          type="button"
                          onClick={() => togglePermission(row.id, col)}
                          className={`flex size-[18px] items-center justify-center rounded-[5px] border transition-colors ${
                            checked
                              ? 'border-[#0f766e] bg-[#0f766e] text-white'
                              : 'border-[#cbd5e1] bg-white hover:border-[#0f766e]'
                          }`}
                        >
                          {checked && <Check className="size-3" />}
                        </button>
                      </div>
                    );
                  })}
                </div>
              ))}
            </div>

            <p className="mt-4 text-xs leading-relaxed text-[#475569]">
              Người dùng chỉ thấy chức năng và dữ liệu đúng vai trò. Mọi thay
              đổi quyền được ghi vào nhật ký thao tác.
            </p>

            <button
              type="button"
              onClick={handleSavePermissions}
              className="mt-4 inline-flex h-10 w-full items-center justify-center gap-2 rounded-[10px] bg-[#0f766e] text-sm font-semibold text-white hover:bg-[#115e59]"
            >
              <Check className="size-[18px]" />
              Lưu thay đổi phân quyền
            </button>
          </div>
        </div>
      </div>

      {/* Add User Modal */}
      {addModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="w-full max-w-[440px] rounded-[16px] bg-white p-6 shadow-xl">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-bold text-[#0f172a]">
                Thêm người dùng mới
              </h3>
              <button
                type="button"
                onClick={() => setAddModalOpen(false)}
                className="rounded-lg p-1 text-[#475569] hover:bg-[#f1f5f9]"
              >
                <X className="size-5" />
              </button>
            </div>
            <form onSubmit={handleCreateUser} className="mt-4 space-y-4">
              <div>
                <label className="block text-xs font-medium text-[#475569]">
                  Họ tên *
                </label>
                <input
                  type="text"
                  value={newName}
                  onChange={(e) => setNewName(e.target.value)}
                  placeholder="Ví dụ: Nguyễn Minh Khôi"
                  className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm focus:border-[#0f766e] focus:outline-none"
                  required
                />
              </div>
              <div>
                <label className="block text-xs font-medium text-[#475569]">
                  Tên đăng nhập *
                </label>
                <input
                  type="text"
                  value={newUsername}
                  onChange={(e) => setNewUsername(e.target.value)}
                  placeholder="Ví dụ: nv.khoi.kho"
                  className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm focus:border-[#0f766e] focus:outline-none"
                  required
                />
              </div>
              <div>
                <label className="block text-xs font-medium text-[#475569]">
                  Vai trò
                </label>
                <select
                  value={newRole}
                  onChange={(e) => setNewRole(e.target.value as UserRole)}
                  className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm focus:border-[#0f766e] focus:outline-none"
                >
                  <option value="Nhân viên kho">Nhân viên kho</option>
                  <option value="Quản lý kho">Quản lý kho</option>
                  <option value="Chủ shop">Chủ shop</option>
                  <option value="Quản trị HT">Quản trị HT</option>
                </select>
              </div>
              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setAddModalOpen(false)}
                  className="rounded-[10px] border border-[#e2e8f0] px-4 py-2 text-sm font-medium text-[#475569]"
                >
                  Hủy
                </button>
                <button
                  type="submit"
                  className="rounded-[10px] bg-[#0f766e] px-4 py-2 text-sm font-semibold text-white hover:bg-[#115e59]"
                >
                  Tạo tài khoản
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};
