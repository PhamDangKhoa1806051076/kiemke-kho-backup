# QL17-M · Web Quản trị Kiểm Kê Kho

Giao diện Web quản trị responsive (React + TypeScript + Tailwind CSS) được xây dựng theo thiết kế Figma **QL17-M – UI/UX MVP (Mobile + Web) – Nhóm CLAUDE**.

## Các màn hình đã triển khai (`W01`–`W08`)
- `W01` · Đăng nhập Web quản trị (phân quyền 3 vai trò, quên mật khẩu OTP)
- `W02` · Quản lý người dùng & phân quyền (bảng tài khoản + ma trận phân quyền + thêm người dùng)
- `W03` · Danh mục hàng hóa & Drawer Import Excel (kiểm tra lỗi, ẩn danh PII)
- `W04` · Quản lý vị trí kho (sơ đồ khu vực/kệ, lưới ô kệ 4×3, sửa kệ & mã QR)
- `W05` · Bảng đối chiếu chênh lệch (Khớp / Thừa / Thiếu, stepper trạng thái phiên)
- `W06` · Modal duyệt điều chỉnh tồn kho (bắt buộc nhập lý do ≥ 20 ký tự, lưu vết bất biến)
- `W07` · Dashboard báo cáo kiểm kê & Xuất Excel (`≤ 5 phút`, biểu đồ cột & donut)
- `W08` · Chatbot AI – cấu hình, giám sát, nhật ký hội thoại & nút tắt khẩn cấp

## Chạy cục bộ
```bash
npm install
npm run dev
```

## Build kiểm tra
```bash
npm run build
```
