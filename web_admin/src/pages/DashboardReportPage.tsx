import React, { useState } from 'react';
import {
  BarChart3,
  Calendar,
  Check,
  ChevronDown,
  ClipboardList,
  Clock,
  Download,
  Filter,
} from 'lucide-react';
import { Badge } from '../components/Badge';
import { DISCREPANCY_TREND_BARS } from '../data/mockData';

export const DashboardReportPage: React.FC = () => {
  const [dateRange, setDateRange] = useState('01/12 – 12/12/2026');
  const [exportReady, setExportReady] = useState(true);
  const [exporting, setExporting] = useState(false);

  const handleExportExcel = () => {
    setExporting(true);
    setTimeout(() => {
      setExporting(false);
      setExportReady(true);
    }, 500);
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-[24px] font-bold text-[#0f172a]">
            Dashboard báo cáo kiểm kê
          </h1>
          <p className="mt-1 text-sm text-[#475569]">
            Kho Tân Bình · cập nhật 10:55 hôm nay
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <div className="relative">
            <select
              value={dateRange}
              onChange={(e) => setDateRange(e.target.value)}
              className="h-10 appearance-none rounded-[10px] border border-[#e2e8f0] bg-white pl-9 pr-9 text-sm font-medium text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
            >
              <option>01/12 – 12/12/2026</option>
              <option>01/11 – 30/11/2026</option>
              <option>Quý IV / 2026</option>
            </select>
            <Calendar className="pointer-events-none absolute left-3 top-3 size-4 text-[#475569]" />
            <ChevronDown className="pointer-events-none absolute right-3 top-3 size-4 text-[#475569]" />
          </div>

          <button
            type="button"
            onClick={handleExportExcel}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            <Download className="size-[18px]" />
            Xuất Excel
            <ChevronDown className="size-4" />
          </button>
        </div>
      </div>

      {/* Top 4 KPI Cards */}
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-4">
          <div className="flex items-center gap-2.5">
            <div className="flex size-8 items-center justify-center rounded-[8px] bg-[#ccfbf1] text-[#0f766e]">
              <ClipboardList className="size-[18px]" />
            </div>
            <span className="text-sm font-medium text-[#475569]">
              Phiên kiểm kê
            </span>
          </div>
          <p className="mt-3 text-[26px] font-bold text-[#0f172a]">12 phiên</p>
          <p className="mt-1 text-xs font-medium text-[#16a34a]">
            ▲ 3 phiên so với tháng 11
          </p>
        </div>

        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-4">
          <div className="flex items-center gap-2.5">
            <div className="flex size-8 items-center justify-center rounded-[8px] bg-[#dbeafe] text-[#2563eb]">
              <Filter className="size-[18px]" />
            </div>
            <span className="text-sm font-medium text-[#475569]">
              Tỷ lệ chênh lệch TB
            </span>
          </div>
          <p className="mt-3 text-[26px] font-bold text-[#0f172a]">2,1%</p>
          <p className="mt-1 text-xs font-medium text-[#16a34a]">
            ▼ từ 6,4% trước khi dùng app
          </p>
        </div>

        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-4">
          <div className="flex items-center gap-2.5">
            <div className="flex size-8 items-center justify-center rounded-[8px] bg-[#fee2e2] text-[#dc2626]">
              <BarChart3 className="size-[18px]" />
            </div>
            <span className="text-sm font-medium text-[#475569]">
              Giá trị chênh lệch ròng
            </span>
          </div>
          <p className="mt-3 text-[26px] font-bold text-[#dc2626]">
            −9,8 tr ₫
          </p>
          <p className="mt-1 text-xs text-[#475569]">
            Thiếu 11,2 tr · Thừa 1,4 tr
          </p>
        </div>

        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-4">
          <div className="flex items-center gap-2.5">
            <div className="flex size-8 items-center justify-center rounded-[8px] bg-[#dcfce7] text-[#16a34a]">
              <Clock className="size-[18px]" />
            </div>
            <span className="text-sm font-medium text-[#475569]">
              Thời gian TB / phiên
            </span>
          </div>
          <p className="mt-3 text-[26px] font-bold text-[#0f172a]">3,2 giờ</p>
          <p className="mt-1 text-xs font-medium text-[#16a34a]">
            ▼ 46% so với kiểm giấy
          </p>
        </div>
      </div>

      {/* Row 2: Bar Chart (8 cols) + Donut Chart (4 cols) */}
      <div className="grid grid-cols-1 gap-4 xl:grid-cols-12">
        <div className="xl:col-span-8 rounded-[16px] border border-[#e2e8f0] bg-white p-5">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2 className="text-base font-bold text-[#0f172a]">
              Tỷ lệ chênh lệch theo phiên (%)
            </h2>
            <Badge tone="teal">Mục tiêu ≤ 2,5%</Badge>
          </div>

          {/* Bar Chart */}
          <div className="mt-6 flex h-[170px] items-end justify-between gap-2 border-b border-[#e2e8f0] pb-2">
            {DISCREPANCY_TREND_BARS.map((bar) => {
              const heightPct = Math.round((bar.rate / 7.5) * 100);
              return (
                <div
                  key={bar.session}
                  className="flex flex-1 flex-col items-center justify-end h-full"
                >
                  <span className="mb-1.5 text-xs font-semibold text-[#475569]">
                    {bar.rate.toString().replace('.', ',')}
                  </span>
                  <div
                    style={{ height: `${heightPct}%` }}
                    className={`w-full max-w-[40px] rounded-t-[6px] transition-all ${
                      bar.metTarget ? 'bg-[#0f766e]' : 'bg-[#d97706]'
                    }`}
                  />
                  <span className="mt-2 text-xs text-[#475569]">
                    {bar.session}
                  </span>
                </div>
              );
            })}
          </div>

          <div className="mt-4 flex flex-wrap items-center gap-5 text-xs text-[#475569]">
            <span className="flex items-center gap-2">
              <span className="size-2.5 rounded-sm bg-[#d97706]" />
              Vượt mục tiêu
            </span>
            <span className="flex items-center gap-2">
              <span className="size-2.5 rounded-sm bg-[#0f766e]" />
              Đạt mục tiêu
            </span>
          </div>
        </div>

        <div className="xl:col-span-4 rounded-[16px] border border-[#e2e8f0] bg-white p-5">
          <h2 className="text-base font-bold text-[#0f172a]">
            Phân loại kết quả (mã hàng)
          </h2>

          <div className="mt-5 flex flex-wrap items-center justify-center gap-6">
            {/* CSS Conic-gradient Donut */}
            <div
              className="relative flex size-[150px] items-center justify-center rounded-full"
              style={{
                background:
                  'conic-gradient(#16a34a 0% 86%, #2563eb 86% 91%, #dc2626 91% 100%)',
              }}
            >
              <div className="flex size-[104px] flex-col items-center justify-center rounded-full bg-white text-center">
                <span className="text-[22px] font-bold text-[#0f172a]">
                  2.880
                </span>
                <span className="text-xs text-[#475569]">mã đã kiểm</span>
              </div>
            </div>

            <div className="space-y-3 text-sm">
              <div className="flex items-center justify-between gap-4">
                <span className="flex items-center gap-2 text-[#0f172a]">
                  <span className="size-2.5 rounded-sm bg-[#16a34a]" />
                  Khớp
                </span>
                <span className="font-bold text-[#0f172a]">86%</span>
              </div>
              <div className="flex items-center justify-between gap-4">
                <span className="flex items-center gap-2 text-[#0f172a]">
                  <span className="size-2.5 rounded-sm bg-[#2563eb]" />
                  Thừa
                </span>
                <span className="font-bold text-[#0f172a]">5%</span>
              </div>
              <div className="flex items-center justify-between gap-4">
                <span className="flex items-center gap-2 text-[#0f172a]">
                  <span className="size-2.5 rounded-sm bg-[#dc2626]" />
                  Thiếu
                </span>
                <span className="font-bold text-[#0f172a]">9%</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Row 3: Breakdowns + Export Card */}
      <div className="grid grid-cols-1 gap-4 lg:grid-cols-3">
        {/* Theo nhóm hàng */}
        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-5 space-y-4">
          <h2 className="text-base font-bold text-[#0f172a]">Theo nhóm hàng</h2>
          {[
            { name: 'Đồ uống', value: '3,4%', pct: 68, color: 'bg-[#d97706]' },
            {
              name: 'Thực phẩm khô',
              value: '1,8%',
              pct: 36,
              color: 'bg-[#0f766e]',
            },
            {
              name: 'Hóa mỹ phẩm',
              value: '1,2%',
              pct: 24,
              color: 'bg-[#0f766e]',
            },
            { name: 'Gia vị', value: '0,9%', pct: 18, color: 'bg-[#0f766e]' },
          ].map((row) => (
            <div key={row.name} className="space-y-1.5">
              <div className="flex items-center justify-between text-sm">
                <span className="text-[#0f172a]">{row.name}</span>
                <span className="font-semibold text-[#0f172a]">
                  {row.value}
                </span>
              </div>
              <div className="h-2 w-full rounded-full bg-[#e2e8f0]">
                <div
                  style={{ width: `${row.pct}%` }}
                  className={`h-2 rounded-full ${row.color}`}
                />
              </div>
            </div>
          ))}
        </div>

        {/* Theo vị trí kho */}
        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-5 space-y-4">
          <h2 className="text-base font-bold text-[#0f172a]">
            Theo vị trí kho
          </h2>
          {[
            {
              name: 'Khu A – Đồ uống',
              value: '3,1%',
              pct: 62,
              color: 'bg-[#d97706]',
            },
            {
              name: 'Khu B – Thực phẩm khô',
              value: '1,6%',
              pct: 32,
              color: 'bg-[#0f766e]',
            },
            {
              name: 'Khu C – Hóa mỹ phẩm',
              value: '1,1%',
              pct: 22,
              color: 'bg-[#0f766e]',
            },
          ].map((row) => (
            <div key={row.name} className="space-y-1.5">
              <div className="flex items-center justify-between text-sm">
                <span className="text-[#0f172a]">{row.name}</span>
                <span className="font-semibold text-[#0f172a]">
                  {row.value}
                </span>
              </div>
              <div className="h-2 w-full rounded-full bg-[#e2e8f0]">
                <div
                  style={{ width: `${row.pct}%` }}
                  className={`h-2 rounded-full ${row.color}`}
                />
              </div>
            </div>
          ))}
        </div>

        {/* Xuất báo cáo Excel */}
        <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-5 space-y-3.5">
          <div className="flex items-center justify-between gap-2">
            <h2 className="text-base font-bold text-[#0f172a]">
              Xuất báo cáo Excel
            </h2>
            <Badge tone="green">≤ 5 phút</Badge>
          </div>

          <div className="flex items-start gap-2.5 rounded-[12px] border border-[#e2e8f0] p-3">
            <span className="mt-0.5 flex size-[18px] shrink-0 items-center justify-center rounded-full bg-[#0f766e] text-white">
              <Check className="size-3" />
            </span>
            <div>
              <p className="text-sm font-semibold text-[#0f172a]">
                Báo cáo tổng hợp kết quả kiểm kê
              </p>
              <p className="text-xs text-[#475569]">
                Theo phiên · nhóm hàng · vị trí
              </p>
            </div>
          </div>

          <div className="flex items-start gap-2.5 rounded-[12px] border border-[#e2e8f0] p-3">
            <span className="mt-0.5 flex size-[18px] shrink-0 items-center justify-center rounded-full bg-[#0f766e] text-white">
              <Check className="size-3" />
            </span>
            <div>
              <p className="text-sm font-semibold text-[#0f172a]">
                Bảng kê chênh lệch (kế toán – thuế)
              </p>
              <p className="text-xs text-[#475569]">
                Chi tiết thừa/thiếu, người kiểm, người duyệt, lý do
              </p>
            </div>
          </div>

          <button
            type="button"
            onClick={handleExportExcel}
            className="inline-flex h-10 w-full items-center justify-center gap-2 rounded-[10px] bg-[#0f766e] text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            <Download className="size-[18px]" />
            {exporting ? 'Đang xuất file...' : 'Xuất Excel (.xlsx)'}
          </button>

          {exportReady && (
            <div className="flex items-center gap-2 rounded-[10px] bg-[#dcfce7] px-3 py-2.5 text-xs font-medium text-[#16a34a]">
              <Check className="size-4 shrink-0" />
              <span>
                BaoCao_KiemKe_T12-2026.xlsx đã sẵn sàng · tạo trong 2,4 giây
              </span>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};
