import React, { useState } from 'react';
import {
  Check,
  ChevronDown,
  ChevronRight,
  LayoutGrid,
  Plus,
  QrCode,
  FileSpreadsheet,
  X,
} from 'lucide-react';
import { Badge, BadgeTone } from '../components/Badge';
import { INITIAL_SHELVES, WAREHOUSE_ZONES } from '../data/mockData';
import { ShelfItem, ShelfStatus } from '../types';

export const LocationsPage: React.FC = () => {
  const [shelves, setShelves] = useState<ShelfItem[]>(INITIAL_SHELVES);
  const [expandedZone, setExpandedZone] = useState<string>('A');
  const [selectedShelfId, setSelectedShelfId] = useState<string>('A2');
  const [toast, setToast] = useState<string | null>(null);

  const selectedShelf =
    shelves.find((s) => s.id === selectedShelfId) ?? shelves[1];

  const [editCode, setEditCode] = useState(selectedShelf.id);
  const [editZone, setEditZone] = useState(selectedShelf.zoneName);
  const [editDesc, setEditDesc] = useState(selectedShelf.description);
  const [editStructure, setEditStructure] = useState(
    `${selectedShelf.layers} tầng × ${selectedShelf.slotsPerLayer} ô`,
  );

  const selectShelf = (shelf: ShelfItem) => {
    setSelectedShelfId(shelf.id);
    setEditCode(shelf.id);
    setEditZone(shelf.zoneName);
    setEditDesc(shelf.description);
    setEditStructure(`${shelf.layers} tầng × ${shelf.slotsPerLayer} ô`);
  };

  const statusTone = (status: ShelfStatus): BadgeTone => {
    switch (status) {
      case 'Đã kiểm':
        return 'green';
      case 'Đang kiểm':
        return 'blue';
      case 'Chưa kiểm':
        return 'slate';
    }
  };

  const showToast = (msg: string) => {
    setToast(msg);
    setTimeout(() => setToast(null), 3000);
  };

  const handleSaveShelf = (e: React.FormEvent) => {
    e.preventDefault();
    setShelves((prev) =>
      prev.map((s) =>
        s.id === selectedShelf.id
          ? {
              ...s,
              description: editDesc,
              zoneName: editZone,
            }
          : s,
      ),
    );
    showToast(`Đã lưu thay đổi cho kệ ${editCode}.`);
  };

  return (
    <div className="space-y-5">
      {/* Header */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div>
          <h1 className="text-[24px] font-bold text-[#0f172a]">Vị trí kho</h1>
          <p className="mt-1 text-sm text-[#475569]">
            Kho Tân Bình · 3 khu vực · 15 kệ · 180 ô
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <button
            type="button"
            onClick={() => showToast('Đã tạo khu vực mới: Khu D – Hàng lạnh')}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white px-4 text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
          >
            <Plus className="size-[18px] text-[#475569]" />
            Thêm khu vực
          </button>
          <button
            type="button"
            onClick={() => showToast('Đã thêm kệ mới vào Khu A')}
            className="inline-flex h-10 items-center gap-2 rounded-[10px] bg-[#0f766e] px-4 text-sm font-semibold text-white hover:bg-[#115e59]"
          >
            <Plus className="size-[18px]" />
            Thêm kệ
          </button>
        </div>
      </div>

      {toast && (
        <div className="rounded-[12px] border border-[#bbf7d0] bg-[#dcfce7] px-4 py-2.5 text-sm font-medium text-[#16a34a]">
          {toast}
        </div>
      )}

      {/* 3-Column Responsive Grid */}
      <div className="grid grid-cols-1 gap-5 lg:grid-cols-12">
        {/* Left: Sơ đồ kho (3 cols) */}
        <div className="lg:col-span-3">
          <div className="rounded-[16px] border border-[#e2e8f0] bg-white p-4">
            <h2 className="text-base font-bold text-[#0f172a]">Sơ đồ kho</h2>
            <div className="mt-3 space-y-1">
              {WAREHOUSE_ZONES.map((zone) => {
                const isExpanded = expandedZone === zone.id;
                return (
                  <div key={zone.id}>
                    <button
                      type="button"
                      onClick={() =>
                        setExpandedZone(isExpanded ? '' : zone.id)
                      }
                      className={`flex w-full items-center justify-between rounded-[10px] px-2.5 py-2 text-left text-sm font-semibold transition-colors ${
                        isExpanded
                          ? 'bg-[#f1f5f9] text-[#0f172a]'
                          : 'text-[#475569] hover:bg-[#f8fafc]'
                      }`}
                    >
                      <span className="flex items-center gap-2 truncate">
                        {isExpanded ? (
                          <ChevronDown className="size-4 text-[#0f766e] shrink-0" />
                        ) : (
                          <ChevronRight className="size-4 shrink-0" />
                        )}
                        <span className="truncate">{zone.name}</span>
                      </span>
                      <span className="text-xs font-normal text-[#475569] shrink-0 ml-1">
                        {zone.shelfCount} kệ
                      </span>
                    </button>

                    {isExpanded && zone.id === 'A' && (
                      <div className="mt-1 space-y-1 pl-4">
                        {shelves.map((shelf) => {
                          const active = shelf.id === selectedShelf.id;
                          return (
                            <button
                              key={shelf.id}
                              type="button"
                              onClick={() => selectShelf(shelf)}
                              className={`flex w-full items-center justify-between rounded-[8px] px-3 py-2 text-sm transition-colors ${
                                active
                                  ? 'bg-[#ccfbf1] font-semibold text-[#0f766e]'
                                  : 'text-[#475569] hover:bg-[#f8fafc]'
                              }`}
                            >
                              <span className="flex items-center gap-2">
                                <LayoutGrid className="size-4" />
                                {shelf.code}
                              </span>
                              <span className="text-xs">
                                {shelf.layers * shelf.slotsPerLayer} ô
                              </span>
                            </button>
                          );
                        })}
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        </div>

        {/* Center: Zone KPIs + Shelf Grid (6 cols) */}
        <div className="lg:col-span-6 space-y-4">
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
            {[
              { label: 'Số kệ', value: '6' },
              { label: 'Số ô', value: '72' },
              { label: 'Mã SKU', value: '312' },
              { label: 'Phiên gần nhất', value: 'PKK-1215' },
            ].map((stat, idx) => (
              <div
                key={idx}
                className="rounded-[14px] border border-[#e2e8f0] bg-white p-3.5"
              >
                <p className="text-xs text-[#475569]">{stat.label}</p>
                <p className="mt-1 text-xl font-bold text-[#0f172a]">
                  {stat.value}
                </p>
              </div>
            ))}
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
            {shelves.map((shelf) => {
              const isSelected = shelf.id === selectedShelf.id;
              return (
                <button
                  key={shelf.id}
                  type="button"
                  onClick={() => selectShelf(shelf)}
                  className={`rounded-[14px] border bg-white p-4 text-left transition-all ${
                    isSelected
                      ? 'border-2 border-[#0f766e] shadow-sm'
                      : 'border-[#e2e8f0] hover:border-[#94a3b8]'
                  }`}
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-base font-bold text-[#0f172a]">
                      {shelf.code}
                    </span>
                    <Badge tone={statusTone(shelf.status)}>
                      {shelf.status}
                    </Badge>
                  </div>
                  <p className="mt-1.5 text-xs text-[#475569]">
                    {shelf.layers} tầng × {shelf.slotsPerLayer} ô ·{' '}
                    {shelf.skuCount} SKU
                  </p>

                  {/* 4 x 3 visual slot grid */}
                  <div className="mt-3 grid grid-cols-4 gap-1.5">
                    {shelf.slotStates.map((st, idx) => (
                      <div
                        key={idx}
                        className={`h-4 rounded-[4px] ${
                          st === 'done'
                            ? 'bg-[#16a34a]'
                            : st === 'active'
                              ? 'bg-[#2563eb]'
                              : 'bg-[#e2e8f0]'
                        }`}
                      />
                    ))}
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        {/* Right: Shelf Editor Card (3 cols) */}
        <div className="lg:col-span-3">
          <form
            onSubmit={handleSaveShelf}
            className="rounded-[16px] border border-[#e2e8f0] bg-white p-5 space-y-3.5"
          >
            <div className="flex items-center justify-between">
              <h2 className="text-base font-bold text-[#0f172a]">
                Sửa kệ {editCode}
              </h2>
              <X className="size-4 text-[#94a3b8]" />
            </div>

            <div>
              <label className="block text-xs font-medium text-[#475569]">
                Mã vị trí
              </label>
              <input
                type="text"
                value={editCode}
                onChange={(e) => setEditCode(e.target.value)}
                className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
              />
            </div>

            <div>
              <label className="block text-xs font-medium text-[#475569]">
                Khu vực
              </label>
              <select
                value={editZone}
                onChange={(e) => setEditZone(e.target.value)}
                className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
              >
                <option value="Khu A – Đồ uống">Khu A – Đồ uống</option>
                <option value="Khu B – Thực phẩm khô">
                  Khu B – Thực phẩm khô
                </option>
                <option value="Khu C – Hóa mỹ phẩm">
                  Khu C – Hóa mỹ phẩm
                </option>
              </select>
            </div>

            <div>
              <label className="block text-xs font-medium text-[#475569]">
                Mô tả
              </label>
              <input
                type="text"
                value={editDesc}
                onChange={(e) => setEditDesc(e.target.value)}
                className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
              />
            </div>

            <div>
              <label className="block text-xs font-medium text-[#475569]">
                Cấu trúc
              </label>
              <input
                type="text"
                value={editStructure}
                onChange={(e) => setEditStructure(e.target.value)}
                className="mt-1 h-10 w-full rounded-[10px] border border-[#e2e8f0] px-3 text-sm text-[#0f172a] focus:border-[#0f766e] focus:outline-none"
              />
            </div>

            <div className="flex items-center gap-3 rounded-[12px] border border-[#e2e8f0] bg-[#f8fafc] p-3">
              <div className="flex size-14 items-center justify-center rounded-[10px] border border-[#e2e8f0] bg-white text-[#0f172a] shrink-0">
                <QrCode className="size-9" />
              </div>
              <div className="min-w-0">
                <p className="text-xs font-semibold text-[#0f172a]">
                  Mã vị trí: LOC-{editCode}
                </p>
                <p className="mt-0.5 text-[11px] text-[#475569]">
                  Quét để xác nhận đúng kệ
                </p>
              </div>
            </div>

            <button
              type="button"
              onClick={() =>
                showToast(`Đang in tem mã QR vị trí LOC-${editCode}`)
              }
              className="inline-flex h-10 w-full items-center justify-center gap-2 rounded-[10px] border border-[#e2e8f0] bg-white text-sm font-semibold text-[#0f172a] hover:bg-[#f8fafc]"
            >
              <FileSpreadsheet className="size-4 text-[#475569]" />
              In tem vị trí
            </button>

            <button
              type="submit"
              className="inline-flex h-10 w-full items-center justify-center gap-2 rounded-[10px] bg-[#0f766e] text-sm font-semibold text-white hover:bg-[#115e59]"
            >
              <Check className="size-4" />
              Lưu thay đổi
            </button>
          </form>
        </div>
      </div>
    </div>
  );
};
