# QL17-M Mobile App (`mobile_app`)

Ứng dụng di động Flutter thuộc dự án **QL17-M – Kiểm Kê Kho bằng Quét mã vạch tích hợp Chatbot AI** (Nhóm CLAUDE).

## Giao diện MVP Kiểm kê kho (`M01`–`M08`)
- `M01` · Đăng nhập (`M01LoginScreen`)
- `M02` · Đổi mật khẩu / Quên mật khẩu (`M02ChangePasswordScreen`)
- `M03` · Phiên kiểm kê được phân công & tiến độ (`M03SessionsScreen`)
- `M04` · Camera quét mã vạch (`M04ScannerScreen`)
- `M05` · Nhập số lượng sau khi quét (`M05QuantitySheet`)
- `M06` · Popup cảnh báo quét trùng: cộng dồn / kiểm lại (`M06DuplicateDialog`)
- `M07` · Offline – lưu tạm & hàng chờ đồng bộ (`M07OfflineSyncScreen`)
- `M08` · Chatbot AI hướng dẫn 24/7 (`M08ChatbotScreen`)

## Mô-đun UnitSwap v2 (tích hợp sẵn)
- Chuyển đổi trực tiếp theo thời gian thực cho **Nhiệt độ** (`°C`, `°F`, `K`), **Khối lượng** (`g`, `kg`, `tấn`, `lb`), **Độ dài** (`cm`, `m`, `km`, `in`), **Diện tích** và **Thể tích**.
- So sánh đa đơn vị, mốc tham khảo nhanh (Quick presets), đảo chiều đơn vị, sao chép kết quả, ghim & hoàn tác lịch sử chuyển đổi.
- Đa ngôn ngữ **Tiếng Việt / English** (`flutter_localizations` + `l10n`), giao diện **Sáng / Tối** (WCAG AA) và lưu tùy chọn cục bộ bằng `shared_preferences`.

## Cấu trúc mã nguồn
- `lib/ui/features/stocktaking/`: Toàn bộ màn hình MVP Kiểm kê kho `M01`–`M08`.
- `lib/ui/core/theme/ql17m_theme.dart`: Bộ token màu & theme theo Figma UI Kit.
- `lib/domain/`: Mô hình dữ liệu, bộ quy đổi (`TemperatureConverter`, `LinearUnitConverter`, `ConverterRegistry`) và định dạng số (`NumberFormatter`).
- `lib/data/`: Repository lưu trữ cục bộ (`SharedPreferencesRepository`, `InMemoryPreferencesRepository`).
- `lib/ui/features/converter/`: Giao diện, ViewModel và widget của UnitSwap v2.
- `lib/l10n/`: Tệp chuỗi ngôn ngữ `app_vi.arb`, `app_en.arb` và mã sinh tự động.
- `test/`: Unit test cho domain/data/ViewModel và widget/a11y test toàn màn hình.

## Hướng dẫn phát triển & kiểm thử
```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

## Cấu hình ký bản phát hành Android (Release Signing)
Bản build release yêu cầu cấu hình upload keystore thật và không fallback sang debug key:
1. Sao chép `android/key.properties.example` thành `android/key.properties`.
2. Điền thông tin `storeFile`, `storePassword`, `keyAlias`, `keyPassword` của production keystore.
3. Không commit `android/key.properties` hay tệp `.jks` lên Git (đã được loại trừ trong `.gitignore`).
