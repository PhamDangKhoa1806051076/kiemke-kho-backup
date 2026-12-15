import React, { useMemo, useState } from 'react';
import {
  AlertTriangle,
  Check,
  Download,
  FileSpreadsheet,
  Pencil,
  Plus,
  Search,
  Trash2,
  Upload,
  X,
} from 'lucide-react';
import { Badge, BadgeTone } from '../components/Badge';
import { EXCEL_IMPORT_ERRORS, INITIAL_PRODUCTS } from '../data/mockData';
import { BarcodeType, ProductItem } from '../types';

export const CatalogPage: React.FC = () => {
  const [products, setProducts] = useState<ProductItem[]>(INITIAL_PRODUCTS);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [search, setSearch] = useState('');
  const [categoryFilter, setCategoryFilter] = useState('Tất cả');
  const [zoneFilter, setZoneFilter] = useState('Tất cả');
  const [barcodeFilter, setBarcodeFilter] = useState('Tất cả');

  const [drawerOpen, setDrawerOpen] = useState(true);
  const [addModalOpen, setAddModalOpen] = useState(false);
  const [toast, setToast] = useState<string | null>(null);

  // Add SKU state
  const [newSku, setNewSku] = useState('');
  const [newName, setNewName] = useState('');
  const [newBarcode, setNewBarcode] = useState('');
  const [newBarcodeType, setNewBarcodeType] = useState<BarcodeType>('EAN-13');
  const [newUnit, setNewUnit] = useState('Chai');
  const [newQty, setNewQty] = useState('100');
  const [newLocation, setNewLocation] = useState('A1-01');

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 3500);
  };

  const filtered = useMemo(() => {
    return products.filter((p) => {
      if (categoryFilter !== 'Tất cả' && p.category !== categoryFilter)
        return false;
      if (zoneFilter !== 'Tất cả' && p.zone !== zoneFilter) return false;
      if (barcodeFilter !== 'Tất cả' && p.barcodeType !== barcodeFilter)
        return false;
      if (search.trim()) {
        const q = search.toLowerCase();
        return (
          p.sku.toLowerCase().includes(q) ||
          p.name.toLowerCase().includes(q) ||
          p.barcode.toLowerCase().includes(q)
        );
      }
      return true;
    });
  }, [products, categoryFilter, zoneFilter, barcodeFilter, search]);

  const barcodeTone = (type: BarcodeType): BadgeTone => {
    switch (type) {
      case 'EAN-13':
        return 'blue';
      case 'Code 128':
        return 'teal';
      case 'QR':
        return 'purple';
    }
  };

  const toggleSelect = (id: string) => {
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id],
    );
  };

  const handleAddProduct = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newSku.trim() || !newName.trim()) return;
    const item: ProductItem = {
      id: `pr-${Date.now()}`,
      sku: newSku.trim().toUpperCase(),
      name: newName.trim(),
      barcode: newBarcode.trim() || '8930000000000',
      barcodeType: newBarcodeType,
      unit: newUnit,
      bookQty: Number(newQty) || 0,
      location: newLocation,
      category: 'Đồ uống',
      zone: 'Khu A',
    };
    setProducts((prev) => [item, ...prev]);
    setAddModalOpen(false);
    setNewSku('');
    setNewName('');
    setNewBarcode('');
    showToast(`Đã thêm SKU ${item.sku} vào danh mục.`);
  };

  const handleDelete = (sku: string, id: string) => {
    setProducts((prev) => prev.filter((p) => p.id !== id));
    showToast(`Đã xóa SKU ${sku}.`);
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-[24px] font-bold text-[#0f172a]">
            Danh mục hàng hóa
          </h1>
          <p className="mt-1 text-sm text-[#475569]">
            1.248 mã hàng · cập nhật lần cuối 10:20 hôm nay
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <button
            type="button"
            onClick={() =>
              showToast('Đã tải xuống file mẫu DanhMuc_Mau_v1.xlsx')
            }
            className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
          >
            <Download className="size-[18px] text-[#475569]" />
            Tải file mẫu
          </button>
          <button
            type="button"
            onClick={() => setDrawerOpen(true)}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#0f766e] bg-[#ccfbf1]/40 px-4 text-sm font-semibold text-[#0f766e] hover:bg-[#ccfbf1]"
          >
            <Upload className="size-[18px]" />
            Import Excel
          </button>
          <button
            type="button"
            onClick={() => setAddModalOpen(true)}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            <Plus className="size-[18px]" />
            Thêm SKU
          </button>
        </div>
      </div>

      {toast && (
        <div className="rounded-[12px] border border-[#bbf7d0] bg-[#dcfce7] px-4 py-2.5 text-sm font-medium text-[#16a34a]">
          {toast}
        </div>
      )}

      {/* Filters */}
      <div className="flex flex-wrap items-center gap-2.5">
        <div className="flex h-10 w-full sm:w-[340px] items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-3">
          <Search className="size-[18px] text-[#94a3b8] shrink-0" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Tìm theo SKU, tên hàng, mã vạch"
            className="w-full bg-transparent text-sm text-[#0f172a] placeholder:text-[#94a3b8] focus:outline-none"
          />
        </div>

        <select
          value={categoryFilter}
          onChange={(e) => setCategoryFilter(e.target.value)}
          className="h-10 rounded-[10px] border border-[#e2e8f0] bg-white px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
        >
          <option value="Tất cả">Nhóm hàng: Tất cả</option>
          <option value="Đồ uống">Đồ uống</option>
          <option value="Thực phẩm khô">Thực phẩm khô</option>
          <option value="Hóa mỹ phẩm">Hóa mỹ phẩm</option>
        </select>

        <select
          value={zoneFilter}
          onChange={(e) => setZoneFilter(e.target.value)}
          className="h-10 rounded-[10px] border border-[#e2e8f0] bg-white px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
        >
          <option value="Tất cả">Khu vực: Tất cả</option>
          <option value="Khu A">Khu A</option>
          <option value="Khu B">Khu B</option>
          <option value="Khu C">Khu C</option>
        </select>

        <select
          value={barcodeFilter}
          onChange={(e) => setBarcodeFilter(e.target.value)}
          className="h-10 rounded-[10px] border border-[#e2e8f0] bg-white px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
        >
          <option value="Tất cả">Loại mã: Tất cả</option>
          <option value="EAN-13">EAN-13</option>
          <option value="Code 128">Code 128</option>
          <option value="QR">QR</option>
        </select>
      </div>

      {/* Table */}
      <div className="overflow-x-auto rounded-[16px] border border-[#e2e8f0] bg-white">
        <table className="w-full min-w-[920px] text-left text-sm">
          <thead className="border-b border-[#e2e8f0] bg-[#f8fafc] text-xs font-semibold uppercase text-[#475569]">
            <tr>
              <th className="w-11 px-4 py-3" />
              <th className="px-3 py-3">Mã SKU</th>
              <th className="px-3 py-3">Tên hàng</th>
              <th className="px-3 py-3">Mã vạch</th>
              <th className="px-3 py-3">Loại mã</th>
              <th className="px-3 py-3">ĐVT</th>
              <th className="px-3 py-3 text-right">Tồn sổ sách</th>
              <th className="px-3 py-3">Vị trí</th>
              <th className="px-4 py-3 text-right" />
            </tr>
          </thead>
          <tbody className="divide-y divide-[#e2e8f0]">
            {filtered.map((item) => {
              const checked = selectedIds.includes(item.id);
              return (
                <tr key={item.id} className="hover:bg-[#f8fafc]">
                  <td className="px-4 py-3">
                    <button
                      type="button"
                      onClick={() => toggleSelect(item.id)}
                      className={`flex size-[18px] items-center justify-center rounded-[5px] border ${
                        checked
                          ? 'border-[#0f766e] bg-[#0f766e] text-white'
                          : 'border-[#cbd5e1] bg-white'
                      }`}
                    >
                      {checked && <Check className="size-3" />}
                    </button>
                  </td>
                  <td className="px-3 py-3 font-mono text-[13px] font-semibold text-[#0f766e]">
                    {item.sku}
                  </td>
                  <td className="px-3 py-3 font-medium text-[#0f172a]">
                    {item.name}
                  </td>
                  <td className="px-3 py-3 font-mono text-[13px] text-[#475569]">
                    {item.barcode}
                  </td>
                  <td className="px-3 py-3">
                    <Badge tone={barcodeTone(item.barcodeType)}>
                      {item.barcodeType}
                    </Badge>
                  </td>
                  <td className="px-3 py-3 text-[#475569]">{item.unit}</td>
                  <td className="px-3 py-3 text-right font-semibold text-[#0f172a]">
                    {item.bookQty.toLocaleString('vi-VN')}
                  </td>
                  <td className="px-3 py-3">
                    <span className="rounded-md bg-[#f1f5f9] px-2 py-1 font-mono text-xs font-medium text-[#0f172a]">
                      {item.location}
                    </span>
                  </td>
                  <td className="px-4 py-3 text-right">
                    <div className="inline-flex items-center gap-3">
                      <button
                        type="button"
                        onClick={() =>
                          showToast(`Chế độ sửa nhanh cho ${item.sku}`)
                        }
                        className="text-[#475569] hover:text-[#0f766e]"
                        title="Sửa SKU"
                      >
                        <Pencil className="size-4" />
                      </button>
                      <button
                        type="button"
                        onClick={() => handleDelete(item.sku, item.id)}
                        className="text-[#475569] hover:text-[#dc2626]"
                        title="Xóa SKU"
                      >
                        <Trash2 className="size-4" />
                      </button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>

      {/* Drawer Import Excel (matching Figma W03 right drawer 500px) */}
      {drawerOpen && (
        <div className="fixed inset-0 z-50 flex justify-end bg-black/40">
          <div className="flex h-full w-full max-w-[500px] flex-col bg-white p-6 sm:p-7 shadow-2xl overflow-y-auto">
            {/* Drawer Header */}
            <div className="flex items-start justify-between gap-3">
              <div className="flex items-center gap-3">
                <div className="flex size-10 items-center justify-center rounded-[10px] bg-[#ccfbf1] text-[#0f766e]">
                  <FileSpreadsheet className="size-[22px]" />
                </div>
                <div>
                  <h2 className="text-lg font-bold text-[#0f172a]">
                    Import danh mục từ Excel
                  </h2>
                  <p className="text-[13px] text-[#475569]">
                    Theo file mẫu DanhMuc_Mau_v1.xlsx
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setDrawerOpen(false)}
                className="rounded-lg p-1 text-[#475569] hover:bg-[#f1f5f9]"
              >
                <X className="size-[22px]" />
              </button>
            </div>

            {/* 4-Step Stepper */}
            <div className="mt-5 flex items-center gap-2 text-xs font-medium">
              <div className="flex items-center gap-1.5 text-[#16a34a]">
                <span className="flex size-6 items-center justify-center rounded-full bg-[#dcfce7]">
                  <Check className="size-3.5" />
                </span>
                <span>Tải mẫu</span>
              </div>
              <div className="h-0.5 flex-1 bg-[#16a34a]" />
              <div className="flex items-center gap-1.5 text-[#16a34a]">
                <span className="flex size-6 items-center justify-center rounded-full bg-[#dcfce7]">
                  <Check className="size-3.5" />
                </span>
                <span>Tải file lên</span>
              </div>
              <div className="h-0.5 flex-1 bg-[#0f766e]" />
              <div className="flex items-center gap-1.5 text-[#0f766e] font-semibold">
                <span className="flex size-6 items-center justify-center rounded-full bg-[#0f766e] text-white">
                  3
                </span>
                <span>Kiểm tra</span>
              </div>
              <div className="h-0.5 flex-1 bg-[#e2e8f0]" />
              <div className="flex items-center gap-1.5 text-[#94a3b8]">
                <span className="flex size-6 items-center justify-center rounded-full bg-[#f1f5f9]">
                  4
                </span>
                <span>Xác nhận</span>
              </div>
            </div>

            {/* Drop Zone */}
            <div className="mt-5 flex flex-col items-center justify-center rounded-[14px] border-2 border-dashed border-[#cbd5e1] bg-[#f8fafc] p-5 text-center">
              <Upload className="size-7 text-[#0f766e]" />
              <p className="mt-2 text-sm font-semibold text-[#0f172a]">
                Kéo thả file .xlsx vào đây hoặc chọn file
              </p>
              <p className="mt-1 text-xs text-[#475569]">
                Tối đa 5 MB · 1 sheet · có dòng tiêu đề
              </p>
            </div>

            {/* Uploaded File Card */}
            <div className="mt-4 flex items-center justify-between gap-3 rounded-[12px] border border-[#e2e8f0] bg-white p-3">
              <div className="flex items-center gap-3 min-w-0">
                <FileSpreadsheet className="size-[22px] text-[#0f766e] shrink-0" />
                <div className="min-w-0">
                  <p className="text-sm font-semibold text-[#0f172a] truncate">
                    DanhMuc_HangHoa_12-2026.xlsx
                  </p>
                  <p className="text-xs text-[#475569]">
                    186 KB · 1.248 dòng
                  </p>
                </div>
              </div>
              <Badge tone="green">
                <Check className="size-3" />
                Đã tải lên
              </Badge>
            </div>

            {/* Valid vs Error summary */}
            <div className="mt-4 grid grid-cols-2 gap-3">
              <div className="rounded-[12px] border border-[#bbf7d0] bg-[#f0fdf4] p-3.5">
                <p className="text-2xl font-bold text-[#16a34a]">1.242</p>
                <p className="text-xs font-medium text-[#15803d]">
                  dòng hợp lệ
                </p>
              </div>
              <div className="rounded-[12px] border border-[#fecaca] bg-[#fef2f2] p-3.5">
                <p className="text-2xl font-bold text-[#dc2626]">6</p>
                <p className="text-xs font-medium text-[#b91c1c]">dòng lỗi</p>
              </div>
            </div>

            {/* Error Details */}
            <h3 className="mt-5 text-sm font-semibold text-[#0f172a]">
              Chi tiết lỗi
            </h3>
            <div className="mt-2.5 space-y-2.5">
              {EXCEL_IMPORT_ERRORS.map((err, i) => (
                <div
                  key={i}
                  className="flex items-start gap-2.5 rounded-[10px] border border-[#fee2e2] bg-[#fff5f5] px-3 py-2 text-[13px]"
                >
                  <AlertTriangle className="size-4 text-[#dc2626] mt-0.5 shrink-0" />
                  <div>
                    <span className="font-semibold text-[#dc2626]">
                      {err.row}
                    </span>{' '}
                    <span className="text-[#0f172a]">{err.message}</span>
                  </div>
                </div>
              ))}
            </div>

            {/* Anonymize Note */}
            <div className="mt-4 flex items-center gap-2.5 rounded-[12px] bg-[#f0fdfa] border border-[#ccfbf1] p-3 text-xs text-[#0f766e]">
              <span className="flex size-5 shrink-0 items-center justify-center rounded-full bg-[#0f766e] text-white">
                <Check className="size-3" />
              </span>
              <span>
                Tự động ẩn danh thông tin cá nhân (tên, SĐT, email) trước khi
                lưu
              </span>
            </div>

            <div className="mt-auto pt-6 flex items-center gap-3">
              <button
                type="button"
                onClick={() =>
                  showToast('Đã tải file DanhMuc_Loi_6dong.xlsx')
                }
                className="inline-flex h-11 items-center justify-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
              >
                <Download className="size-[18px] text-[#475569]" />
                Tải file lỗi
              </button>
              <button
                type="button"
                onClick={() => {
                  setDrawerOpen(false);
                  showToast('Đã nhập thành công 1.242 dòng hợp lệ vào kho!');
                }}
                className="inline-flex h-11 flex-1 items-center justify-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59]"
              >
                <Check className="size-[18px]" />
                Nhập 1.242 dòng hợp lệ
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Add SKU Modal */}
      {addModalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="w-full max-w-[460px] rounded-[16px] bg-white p-6 shadow-xl">
            <div className="flex items-center justify-between">
              <h3 className="text-lg font-bold text-[#0f172a]">
                Thêm mã SKU mới
              </h3>
              <button
                type="button"
                onClick={() => setAddModalOpen(false)}
                className="rounded-lg p-1 text-[#475569] hover:bg-[#f1f5f9]"
              >
                <X className="size-5" />
              </button>
            </div>
            <form onSubmit={handleAddProduct} className="mt-4 space-y-3.5">
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#475569]">
                    Mã SKU *
                  </label>
                  <input
                    type="text"
                    value={newSku}
                    onChange={(e) => setNewSku(e.target.value)}
                    placeholder="VD: NU-PEP330"
                    className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                    required
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#475569]">
                    Loại mã
                  </label>
                  <select
                    value={newBarcodeType}
                    onChange={(e) =>
                      setNewBarcodeType(e.target.value as BarcodeType)
                    }
                    className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                  >
                    <option value="EAN-13">EAN-13</option>
                    <option value="Code 128">Code 128</option>
                    <option value="QR">QR</option>
                  </select>
                </div>
              </div>
              <div>
                <label className="block text-xs font-medium text-[#475569]">
                  Tên hàng hóa *
                </label>
                <input
                  type="text"
                  value={newName}
                  onChange={(e) => setNewName(e.target.value)}
                  placeholder="VD: Pepsi lon 330ml"
                  className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                  required
                />
              </div>
              <div className="grid grid-cols-3 gap-3">
                <div>
                  <label className="block text-xs font-medium text-[#475569]">
                    Mã vạch
                  </label>
                  <input
                    type="text"
                    value={newBarcode}
                    onChange={(e) => setNewBarcode(e.target.value)}
                    placeholder="893..."
                    className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#475569]">
                    ĐVT
                  </label>
                  <input
                    type="text"
                    value={newUnit}
                    onChange={(e) => setNewUnit(e.target.value)}
                    className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                  />
                </div>
                <div>
                  <label className="block text-xs font-medium text-[#475569]">
                    Tồn sổ sách
                  </label>
                  <input
                    type="number"
                    value={newQty}
                    onChange={(e) => setNewQty(e.target.value)}
                    className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                  />
                </div>
              </div>
              <div>
                <label className="block text-xs font-medium text-[#475569]">
                  Vị trí kệ
                </label>
                <input
                  type="text"
                  value={newLocation}
                  onChange={(e) => setNewLocation(e.target.value)}
                  className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm"
                />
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
                  Lưu SKU
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};
