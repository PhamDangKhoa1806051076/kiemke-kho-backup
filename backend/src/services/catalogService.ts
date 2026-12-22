import crypto from 'node:crypto';
import { BarcodeType, ProductEntity } from '../domain/entities.js';
import { ConflictError, NotFoundError, ValidationError } from '../domain/errors.js';
import { StocktakingStore } from '../domain/repositories.js';

export interface CreateProductInput {
  sku: string;
  name: string;
  barcode: string;
  barcodeType: BarcodeType;
  unit: string;
  bookQty: number;
  unitPrice: number;
  location: string;
  category: string;
  zone: string;
}

export class CatalogService {
  constructor(private readonly store: StocktakingStore) {}

  listProducts(query?: { q?: string; category?: string; zone?: string }): ProductEntity[] {
    let items = this.store.listProducts();
    if (query?.category && query.category !== 'Tất cả') {
      items = items.filter((p) => p.category === query.category);
    }
    if (query?.zone && query.zone !== 'Tất cả') {
      items = items.filter((p) => p.zone === query.zone);
    }
    if (query?.q?.trim()) {
      const needle = query.q.trim().toLowerCase();
      items = items.filter(
        (p) =>
          p.sku.toLowerCase().includes(needle) ||
          p.name.toLowerCase().includes(needle) ||
          p.barcode.toLowerCase().includes(needle),
      );
    }
    return items;
  }

  lookupByCode(code: string): ProductEntity {
    const trimmed = code.trim();
    if (!trimmed) {
      throw new ValidationError('Mã SKU hoặc mã vạch không được để trống.');
    }
    const found =
      this.store.findProductByBarcode(trimmed) ??
      this.store.findProductBySku(trimmed);
    if (!found) {
      throw new NotFoundError(`Không tìm thấy sản phẩm với mã "${trimmed}".`);
    }
    return found;
  }

  createProduct(input: CreateProductInput): ProductEntity {
    if (!input.sku.trim() || !input.name.trim() || !input.barcode.trim()) {
      throw new ValidationError('SKU, tên hàng và mã vạch là bắt buộc.');
    }
    if (input.bookQty < 0 || !Number.isFinite(input.bookQty)) {
      throw new ValidationError('Tồn sổ sách phải là số không âm.');
    }
    if (this.store.findProductBySku(input.sku.trim())) {
      throw new ConflictError(`Mã SKU "${input.sku.trim()}" đã tồn tại.`);
    }
    if (this.store.findProductByBarcode(input.barcode.trim())) {
      throw new ConflictError(`Mã vạch "${input.barcode.trim()}" đã tồn tại.`);
    }

    const created: ProductEntity = {
      id: `p-${crypto.randomUUID().slice(0, 8)}`,
      sku: input.sku.trim().toUpperCase(),
      name: input.name.trim(),
      barcode: input.barcode.trim(),
      barcodeType: input.barcodeType,
      unit: input.unit.trim() || 'Cái',
      bookQty: Math.trunc(input.bookQty),
      unitPrice: Math.max(0, input.unitPrice),
      location: input.location.trim(),
      category: input.category.trim(),
      zone: input.zone.trim(),
    };
    this.store.saveProduct(created);
    return created;
  }
}
