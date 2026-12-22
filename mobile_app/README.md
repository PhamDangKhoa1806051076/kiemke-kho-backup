# UnitSwap (`mobile_app`)

Ứng dụng di động Flutter chuyển đổi đơn vị nhanh (`UnitSwap` v1.0.0) thuộc dự án **QL17-M** (Nhóm CLAUDE).

## Tính năng chính
- Chuyển đổi trực tiếp theo thời gian thực cho các nhóm đơn vị: **Nhiệt độ** (`°C`, `°F`, `K`), **Khối lượng** (`g`, `kg`, `tấn`, `lb`), và **Độ dài** (`cm`, `m`, `km`, `in`).
- Hỗ trợ mốc tham khảo nhanh (Quick presets), đảo chiều đơn vị, sao chép kết quả và lưu lịch sử chuyển đổi gần đây.
- Đa ngôn ngữ **Tiếng Việt / English** (`flutter_localizations` + `l10n`), giao diện **Sáng / Tối** (WCAG AA) và lưu tùy chọn cục bộ bằng `shared_preferences`.

## Cấu trúc mã nguồn
- `lib/domain/`: Mô hình dữ liệu, bộ quy đổi (`TemperatureConverter`, `LinearUnitConverter`, `ConverterRegistry`) và định dạng số (`NumberFormatter`).
- `lib/data/`: Repository lưu trữ cục bộ (`SharedPreferencesRepository`, `InMemoryPreferencesRepository`).
- `lib/ui/`: Giao diện người dùng, ViewModel (`ConverterViewModel`, `ThemeViewModel`, `LocaleViewModel`), theme và helper bản địa hóa.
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
