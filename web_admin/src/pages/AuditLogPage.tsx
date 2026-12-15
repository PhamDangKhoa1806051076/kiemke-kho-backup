import React from 'react';
import { Lock } from 'lucide-react';
import { Badge } from '../components/Badge';
import { AUDIT_LOGS } from '../data/mockData';

export const AuditLogPage: React.FC = () => {
  return (
    <div className="space-y-5">
      <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-[24px] font-bold text-[#0f172a]">
            Nhật ký thao tác bất biến
          </h1>
          <p className="mt-1 text-sm text-[#475569]">
            Lưu vết 100% thao tác kiểm đếm, duyệt điều chỉnh và phân quyền
          </p>
        </div>
        <Badge tone="teal">
          <Lock className="size-3" />
          Không thể sửa / xóa lịch sử
        </Badge>
      </div>

      <div className="overflow-x-auto rounded-[16px] border border-[#e2e8f0] bg-white">
        <table className="w-full min-w-[780px] text-left text-sm">
          <thead className="border-b border-[#e2e8f0] bg-[#f8fafc] text-xs font-semibold uppercase text-[#475569]">
            <tr>
              <th className="px-4 py-3">Thời điểm</th>
              <th className="px-4 py-3">Người thực hiện</th>
              <th className="px-4 py-3">Vai trò</th>
              <th className="px-4 py-3">Hành động</th>
              <th className="px-4 py-3">Đối tượng</th>
              <th className="px-4 py-3">Chi tiết lưu vết</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#e2e8f0]">
            {AUDIT_LOGS.map((entry) => (
              <tr key={entry.id} className="hover:bg-[#f8fafc]">
                <td className="px-4 py-3 font-mono text-xs text-[#475569]">
                  {entry.time}
                </td>
                <td className="px-4 py-3 font-medium text-[#0f172a]">
                  {entry.actor}
                </td>
                <td className="px-4 py-3">
                  <Badge tone="blue">{entry.role}</Badge>
                </td>
                <td className="px-4 py-3 font-semibold text-[#0f766e]">
                  {entry.action}
                </td>
                <td className="px-4 py-3 font-mono text-xs text-[#0f172a]">
                  {entry.target}
                </td>
                <td className="px-4 py-3 text-[#475569]">{entry.detail}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};
