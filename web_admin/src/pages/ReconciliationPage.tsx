import React, { useMemo, useState } from 'react';
import {
  Check,
  ClipboardList,
  Clock,
  Download,
  Info,
  Lock,
  RefreshCw,
  Search,
  X,
} from 'lucide-react';
import { Badge, BadgeTone } from '../components/Badge';
import { INITIAL_RECONCILIATION } from '../data/mockData';
import { DiscrepancyType, ReconciliationItem } from '../types';

type FilterTab = 'all' | 'diff' | 'Khớp' | 'Thừa' | 'Thiếu';

interface ReconciliationPageProps {
  defaultOpenApprovalModal?: boolean;
}

export const ReconciliationPage: React.FC<ReconciliationPageProps> = ({
  defaultOpenApprovalModal = false,
}) => {
  const [items, setItems] = useState<ReconciliationItem[]>(
    INITIAL_RECONCILIATION,
  );
  const [tab, setTab] = useState<FilterTab>('all');
  const [search, setSearch] = useState('');
  const [approvalOpen, setApprovalOpen] = useState(defaultOpenApprovalModal);
  const [sessionStatus, setSessionStatus] = useState<
    'Chờ duyệt' | 'Hoàn tất' | 'Trả về kiểm lại'
  >('Chờ duyệt');
  const [toast, setToast] = useState<string | null>(null);

  // W06 Modal states
  const [reasonType, setReasonType] = useState(
    'Hao hụt / hư hỏng & chứng từ chưa ghi sổ',
  );
  const [reasonText, setReasonText] = useState(
    'Đã kiểm lại lần 2 ngày 12/12: 24 lon Bia Tiger móp méo đã chuyển kho hàng lỗi; 18 lon Coca thiếu do xuất bù đơn #DH-8812 chưa ghi sổ. Đề nghị điều chỉnh theo số thực tế.',
  );
  const [confirmed, setConfirmed] = useState(true);

  const filtered = useMemo(() => {
    return items.filter((row) => {
      if (tab === 'diff' && row.type === 'Khớp') return false;
      if (
        (tab === 'Khớp' || tab === 'Thừa' || tab === 'Thiếu') &&
        row.type !== tab
      ) {
        return false;
      }
      if (search.trim()) {
        const q = search.toLowerCase();
        return (
          row.sku.toLowerCase().includes(q) ||
          row.name.toLowerCase().includes(q)
        );
      }
      return true;
    });
  }, [items, tab, search]);

  const toggleSelect = (id: string) => {
    setItems((prev) =>
      prev.map((row) =>
        row.id === id ? { ...row, selected: !row.selected } : row,
      ),
    );
  };

  const badgeTone = (type: DiscrepancyType): BadgeTone => {
    switch (type) {
      case 'Khớp':
        return 'green';
      case 'Thừa':
        return 'blue';
      case 'Thiếu':
        return 'red';
    }
  };

  const canApprove = reasonText.trim().length >= 20 && confirmed;

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 4000);
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-3">
            <h1 className="text-[24px] font-bold text-[#0f172a]">
              Đối chiếu chênh lệch · PKK-2026-1215
            </h1>
            <Badge
              tone={
                sessionStatus === 'Hoàn tất'
                  ? 'green'
                  : sessionStatus === 'Trả về kiểm lại'
                    ? 'red'
                    : 'amber'
              }
            >
              <Clock className="size-3" />
              {sessionStatus}
            </Badge>
          </div>
          <p className="mt-1 text-sm text-[#475569]">
            Kiểm kê định kỳ Khu A · NV: Nguyễn Văn An, Lê Minh Tâm · Nộp 16:20
            12/12/2026
          </p>
        </div>

        <button
          type="button"
          onClick={() =>
            showToast('Đã xuất BangKe_ChenhLech_PKK-2026-1215.xlsx')
          }
          className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc] self-start"
        >
          <Download className="size-[18px] text-[#475569]" />
          Xuất bảng kê Excel
        </button>
      </div>

      {toast && (
        <div className="rounded-[12px] border border-[#bbf7d0] bg-[#dcfce7] px-4 py-2.5 text-sm font-medium text-[#16a34a]">
          {toast}
        </div>
      )}

      {/* 4-Step Session Status Stepper */}
      <div className="flex flex-wrap items-center justify-between gap-4 rounded-[14px] border border-[#e2e8f0] bg-white px-5 py-3.5 text-sm">
        <div className="flex flex-wrap items-center gap-3">
          <div className="flex items-center gap-2 text-[#16a34a] font-medium">
            <span className="flex size-6 items-center justify-center rounded-full bg-[#dcfce7]">
              <Check className="size-3.5" />
            </span>
            Nháp
          </div>
          <div className="h-0.5 w-10 sm:w-20 bg-[#16a34a]" />
          <div className="flex items-center gap-2 text-[#16a34a] font-medium">
            <span className="flex size-6 items-center justify-center rounded-full bg-[#dcfce7]">
              <Check className="size-3.5" />
            </span>
            Đang kiểm kê
          </div>
          <div className="h-0.5 w-10 sm:w-20 bg-[#0f766e]" />
          <div className="flex items-center gap-2 text-[#0f766e] font-semibold">
            <span className="flex size-6 items-center justify-center rounded-full bg-[#0f766e] text-white text-xs">
              3
            </span>
            Chờ duyệt
          </div>
          <div className="h-0.5 w-10 sm:w-20 bg-[#e2e8f0]" />
          <div
            className={`flex items-center gap-2 ${
              sessionStatus === 'Hoàn tất'
                ? 'text-[#16a34a] font-semibold'
                : 'text-[#94a3b8]'
            }`}
          >
            <span
              className={`flex size-6 items-center justify-center rounded-full text-xs ${
                sessionStatus === 'Hoàn tất'
                  ? 'bg-[#16a34a] text-white'
                  : 'bg-[#f1f5f9]'
              }`}
            >
              4
            </span>
            Hoàn tất
          </div>
        </div>
        <span className="text-xs text-[#94a3b8]">
          Đã hủy (có thể hủy trước khi duyệt)
        </span>
      </div>

      {/* 5 KPI Summary Cards */}
      <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-5">
        <div className="rounded-[14px] border border-[#e2e8f0] bg-white p-4">
          <p className="text-xs font-medium text-[#475569]">Tổng mã đã kiểm</p>
          <p className="mt-1.5 text-[24px] font-bold text-[#0f172a]">240</p>
          <p className="mt-1 text-xs text-[#475569]">100% kế hoạch khu A</p>
        </div>
        <div className="rounded-[14px] border border-[#e2e8f0] bg-white p-4">
          <p className="flex items-center gap-1.5 text-xs font-medium text-[#475569]">
            <span className="size-2 rounded-full bg-[#16a34a]" />
            Khớp
          </p>
          <p className="mt-1.5 text-[24px] font-bold text-[#16a34a]">198 mã</p>
          <p className="mt-1 text-xs text-[#475569]">82,5%</p>
        </div>
        <div className="rounded-[14px] border border-[#e2e8f0] bg-white p-4">
          <p className="flex items-center gap-1.5 text-xs font-medium text-[#475569]">
            <span className="size-2 rounded-full bg-[#2563eb]" />
            Thừa
          </p>
          <p className="mt-1.5 text-[24px] font-bold text-[#2563eb]">14 mã</p>
          <p className="mt-1 text-xs text-[#475569]">+38 đơn vị</p>
        </div>
        <div className="rounded-[14px] border border-[#e2e8f0] bg-white p-4">
          <p className="flex items-center gap-1.5 text-xs font-medium text-[#475569]">
            <span className="size-2 rounded-full bg-[#dc2626]" />
            Thiếu
          </p>
          <p className="mt-1.5 text-[24px] font-bold text-[#dc2626]">28 mã</p>
          <p className="mt-1 text-xs text-[#475569]">−95 đơn vị</p>
        </div>
        <div className="rounded-[14px] border border-[#e2e8f0] bg-white p-4">
          <p className="text-xs font-medium text-[#475569]">
            Giá trị chênh lệch ròng
          </p>
          <p className="mt-1.5 text-[22px] font-bold text-[#dc2626]">
            −4.250.000 ₫
          </p>
          <p className="mt-1 text-xs text-[#475569]">
            Thừa +412.000 · Thiếu −4.662.000
          </p>
        </div>
      </div>

      {/* Filter Pills + Search */}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-2">
          {[
            { id: 'all' as const, label: 'Tất cả (240)' },
            { id: 'diff' as const, label: 'Chỉ chênh lệch (42)' },
            { id: 'Khớp' as const, label: 'Khớp (198)' },
            { id: 'Thừa' as const, label: 'Thừa (14)' },
            { id: 'Thiếu' as const, label: 'Thiếu (28)' },
          ].map((t) => (
            <button
              key={t.id}
              type="button"
              onClick={() => setTab(t.id)}
              className={`h-9 rounded-full px-3.5 text-[13px] font-medium transition-colors ${
                tab === t.id
                  ? 'bg-[#0f766e] text-white'
                  : 'border border-[#e2e8f0] bg-white text-[#475569] hover:text-[#0f172a]'
              }`}
            >
              {t.label}
            </button>
          ))}
        </div>

        <div className="flex h-9 w-full sm:w-[260px] items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-3">
          <Search className="size-4 text-[#94a3b8] shrink-0" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Tìm SKU / tên hàng"
            className="w-full bg-transparent text-sm text-[#0f172a] placeholder:text-[#94a3b8] focus:outline-none"
          />
        </div>
      </div>

      {/* Reconciliation Table */}
      <div className="overflow-x-auto rounded-[16px] border border-[#e2e8f0] bg-white">
        <table className="w-full min-w-[960px] text-left text-sm">
          <thead className="border-b border-[#e2e8f0] bg-[#f8fafc] text-xs font-semibold uppercase text-[#475569]">
            <tr>
              <th className="w-11 px-4 py-3" />
              <th className="px-3 py-3">Mã SKU</th>
              <th className="px-3 py-3">Tên hàng</th>
              <th className="px-3 py-3">Vị trí</th>
              <th className="px-3 py-3 text-right">Sổ sách</th>
              <th className="px-3 py-3 text-right">Thực tế</th>
              <th className="px-3 py-3 text-right">Chênh lệch</th>
              <th className="px-3 py-3 text-right">Giá trị (₫)</th>
              <th className="px-3 py-3">Phân loại</th>
              <th className="px-4 py-3">Người kiểm</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-[#e2e8f0]">
            {filtered.map((row) => (
              <tr key={row.id} className="hover:bg-[#f8fafc]">
                <td className="px-4 py-3">
                  <button
                    type="button"
                    onClick={() => toggleSelect(row.id)}
                    className={`flex size-[18px] items-center justify-center rounded-[5px] border ${
                      row.selected
                        ? 'border-[#0f766e] bg-[#0f766e] text-white'
                        : 'border-[#cbd5e1] bg-white'
                    }`}
                  >
                    {row.selected && <Check className="size-3" />}
                  </button>
                </td>
                <td className="px-3 py-3 font-mono text-[13px] font-semibold text-[#0f766e]">
                  {row.sku}
                </td>
                <td className="px-3 py-3 font-medium text-[#0f172a]">
                  {row.name}
                </td>
                <td className="px-3 py-3 text-[#475569]">{row.location}</td>
                <td className="px-3 py-3 text-right text-[#0f172a]">
                  {row.bookQty}
                </td>
                <td className="px-3 py-3 text-right font-semibold text-[#0f172a]">
                  {row.actualQty}
                </td>
                <td
                  className={`px-3 py-3 text-right font-semibold ${
                    row.diffQty < 0
                      ? 'text-[#dc2626]'
                      : row.diffQty > 0
                        ? 'text-[#2563eb]'
                        : 'text-[#475569]'
                  }`}
                >
                  {row.diffQty > 0
                    ? `+${row.diffQty}`
                    : row.diffQty < 0
                      ? `−${Math.abs(row.diffQty)}`
                      : '0'}
                </td>
                <td
                  className={`px-3 py-3 text-right font-medium ${
                    row.diffValue < 0
                      ? 'text-[#dc2626]'
                      : row.diffValue > 0
                        ? 'text-[#2563eb]'
                        : 'text-[#475569]'
                  }`}
                >
                  {row.diffValue > 0
                    ? `+${row.diffValue.toLocaleString('vi-VN')}`
                    : row.diffValue < 0
                      ? `−${Math.abs(row.diffValue).toLocaleString('vi-VN')}`
                      : '0'}
                </td>
                <td className="px-3 py-3">
                  <Badge tone={badgeTone(row.type)}>{row.type}</Badge>
                </td>
                <td className="px-4 py-3 text-[#475569]">{row.checker}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Bottom Selection Action Bar */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between rounded-[16px] border border-[#e2e8f0] bg-white px-5 py-3.5 shadow-sm">
        <div className="flex items-center gap-3">
          <span className="flex size-[18px] items-center justify-center rounded-[5px] bg-[#0f766e] text-white">
            <Check className="size-3" />
          </span>
          <p className="text-sm font-semibold text-[#0f172a]">
            Đã chọn 42 dòng chênh lệch · Giá trị ròng −4.250.000 ₫
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <button
            type="button"
            onClick={() => {
              setSessionStatus('Trả về kiểm lại');
              showToast('Đã trả phiên PKK-2026-1215 về nhân viên kho kiểm lại.');
            }}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
          >
            <RefreshCw className="size-4 text-[#475569]" />
            Trả về kiểm lại
          </button>
          <button
            type="button"
            onClick={() => setApprovalOpen(true)}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            <Check className="size-4" />
            Duyệt điều chỉnh
          </button>
        </div>
      </div>

      {/* W06 · Modal duyệt điều chỉnh – bắt buộc nhập lý do */}
      {approvalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4 overflow-y-auto">
          <div className="w-full max-w-[640px] rounded-[20px] bg-white p-6 sm:p-7 shadow-2xl my-auto">
            {/* Modal Header */}
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-center gap-3">
                <div className="flex size-11 items-center justify-center rounded-[12px] bg-[#ccfbf1] text-[#0f766e]">
                  <ClipboardList className="size-6" />
                </div>
                <div>
                  <h2 className="text-xl font-bold text-[#0f172a]">
                    Duyệt điều chỉnh tồn kho
                  </h2>
                  <p className="text-sm text-[#475569]">
                    PKK-2026-1215 · 42 dòng chênh lệch được chọn
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setApprovalOpen(false)}
                className="rounded-lg p-1 text-[#475569] hover:bg-[#f1f5f9]"
              >
                <X className="size-[22px]" />
              </button>
            </div>

            {/* 3 Summary Tiles */}
            <div className="mt-5 grid grid-cols-3 gap-2.5">
              <div className="rounded-[12px] border border-[#bfdbfe] bg-[#eff6ff] p-3">
                <p className="text-xs text-[#2563eb]">Thừa</p>
                <p className="mt-0.5 text-lg font-bold text-[#2563eb]">
                  +38 đv
                </p>
                <p className="text-xs text-[#1d4ed8]">+412.000 ₫</p>
              </div>
              <div className="rounded-[12px] border border-[#fecaca] bg-[#fef2f2] p-3">
                <p className="text-xs text-[#dc2626]">Thiếu</p>
                <p className="mt-0.5 text-lg font-bold text-[#dc2626]">
                  −95 đv
                </p>
                <p className="text-xs text-[#b91c1c]">−4.662.000 ₫</p>
              </div>
              <div className="rounded-[12px] border border-[#e2e8f0] bg-[#f8fafc] p-3">
                <p className="text-xs text-[#475569]">Ròng</p>
                <p className="mt-0.5 text-lg font-bold text-[#0f172a]">
                  −57 đv
                </p>
                <p className="text-xs text-[#dc2626] font-semibold">
                  −4.250.000 ₫
                </p>
              </div>
            </div>

            {/* Reason Category */}
            <div className="mt-4">
              <label className="block text-sm font-semibold text-[#0f172a]">
                Loại lý do <span className="text-[#dc2626]">*</span>
              </label>
              <select
                value={reasonType}
                onChange={(e) => setReasonType(e.target.value)}
                className="mt-1.5 h-11 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
              >
                <option>Hao hụt / hư hỏng & chứng từ chưa ghi sổ</option>
                <option>Nhầm lẫn khi nhập kho / xuất kho trước kỳ</option>
                <option>Hàng mẫu / tặng kèm chưa lập phiếu xuất</option>
              </select>
            </div>

            {/* Mandatory Reason Textarea */}
            <div className="mt-4">
              <label className="block text-sm font-semibold text-[#0f172a]">
                Lý do điều chỉnh (bắt buộc){' '}
                <span className="text-[#dc2626]">*</span>
              </label>
              <div className="mt-1.5 rounded-[12px] border border-[#e2e8f0] p-3 focus-within:border-[#0f766e]">
                <textarea
                  rows={3}
                  maxLength={500}
                  value={reasonText}
                  onChange={(e) => setReasonText(e.target.value)}
                  className="w-full resize-none bg-transparent text-sm text-[#0f172a] focus:outline-none"
                />
                <p className="mt-1 text-right text-xs text-[#94a3b8]">
                  {reasonText.trim().length} / 500
                </p>
              </div>
              <p className="mt-1.5 flex items-center gap-1.5 text-xs text-[#475569]">
                <Info className="size-3.5 text-[#0f766e] shrink-0" />
                Nút “Xác nhận duyệt” chỉ bật khi đã nhập lý do (tối thiểu 20 ký
                tự).
              </p>
            </div>

            {/* Immutable Audit Trail Info */}
            <div className="mt-4 rounded-[12px] border border-[#e2e8f0] bg-[#f8fafc] p-3.5 text-xs space-y-1.5">
              <p className="flex items-center gap-2 font-semibold text-[#0f172a]">
                <Lock className="size-4 text-[#0f766e]" />
                Lưu vết – không thể chỉnh sửa sau khi xác nhận
              </p>
              <div className="grid grid-cols-[140px_1fr] gap-y-1.5 pt-1 text-[#475569]">
                <span>Người kiểm</span>
                <span className="font-medium text-[#0f172a]">
                  Nguyễn Văn An, Lê Minh Tâm
                </span>
                <span>Người duyệt</span>
                <span className="font-medium text-[#0f172a]">
                  Trần Thị Bình (Quản lý kho)
                </span>
                <span>Thời điểm duyệt</span>
                <span>Ghi tự động khi bấm xác nhận</span>
                <span>Số lượng trước / sau</span>
                <span>Lưu cho từng dòng điều chỉnh</span>
              </div>
            </div>

            {/* Confirmation Checkbox */}
            <button
              type="button"
              onClick={() => setConfirmed((v) => !v)}
              className="mt-4 flex items-center gap-2.5 text-left text-sm text-[#0f172a]"
            >
              <span
                className={`flex size-[18px] shrink-0 items-center justify-center rounded-[5px] border ${
                  confirmed
                    ? 'border-[#0f766e] bg-[#0f766e] text-white'
                    : 'border-[#cbd5e1] bg-white'
                }`}
              >
                {confirmed && <Check className="size-3" />}
              </span>
              Tôi xác nhận số liệu đã được đối chiếu và chịu trách nhiệm phê
              duyệt
            </button>

            {/* Footer Buttons */}
            <div className="mt-6 flex flex-wrap items-center justify-between gap-3">
              <button
                type="button"
                onClick={() => setApprovalOpen(false)}
                className="h-10 rounded-[10px] border border-[#e2e8f0] px-4 text-sm font-semibold text-[#475569] hover:bg-[#f8fafc]"
              >
                Hủy
              </button>
              <div className="flex flex-wrap items-center gap-2.5">
                <button
                  type="button"
                  onClick={() => {
                    setSessionStatus('Trả về kiểm lại');
                    setApprovalOpen(false);
                    showToast(
                      'Đã trả phiên PKK-2026-1215 về kiểm lại kèm lý do.',
                    );
                  }}
                  className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
                >
                  <RefreshCw className="size-4 text-[#475569]" />
                  Trả về kiểm lại
                </button>
                <button
                  type="button"
                  disabled={!canApprove}
                  onClick={() => {
                    setSessionStatus('Hoàn tất');
                    setApprovalOpen(false);
                    showToast(
                      'Đã phê duyệt điều chỉnh PKK-2026-1215 và lưu vết bất biến!',
                    );
                  }}
                  className="inline-flex h-10 items-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59] disabled:opacity-40"
                >
                  <Check className="size-4" />
                  Xác nhận duyệt
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};
