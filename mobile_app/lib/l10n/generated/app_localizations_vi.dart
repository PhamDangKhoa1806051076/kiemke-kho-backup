// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Đổi Đơn Vị Nhanh';

  @override
  String get switchToLightTheme => 'Chuyển sang giao diện sáng';

  @override
  String get switchToDarkTheme => 'Chuyển sang giao diện tối';

  @override
  String get changeLanguageTooltip => 'Đổi ngôn ngữ';

  @override
  String get categoryTemperature => 'Nhiệt độ';

  @override
  String get categoryMass => 'Khối lượng';

  @override
  String get categoryLength => 'Độ dài';

  @override
  String get categoryArea => 'Diện tích';

  @override
  String get categoryVolume => 'Thể tích';

  @override
  String get unitCelsiusName => 'Độ C';

  @override
  String get unitFahrenheitName => 'Độ F';

  @override
  String get unitKelvinName => 'Kelvin';

  @override
  String get unitMilligramName => 'Miligram';

  @override
  String get unitGramName => 'Gram';

  @override
  String get unitKilogramName => 'Kilogram';

  @override
  String get unitTonName => 'Tấn';

  @override
  String get unitTonSymbol => 'tấn';

  @override
  String get unitPoundName => 'Pound';

  @override
  String get unitOunceName => 'Ounce';

  @override
  String get unitMillimeterName => 'Milimet';

  @override
  String get unitCentimeterName => 'Centimet';

  @override
  String get unitMeterName => 'Mét';

  @override
  String get unitKilometerName => 'Kilomet';

  @override
  String get unitInchName => 'Inch';

  @override
  String get unitFootName => 'Foot';

  @override
  String get unitSquareCentimeterName => 'Centimet vuông';

  @override
  String get unitSquareMeterName => 'Mét vuông';

  @override
  String get unitHectareName => 'Hecta';

  @override
  String get unitSquareKilometerName => 'Kilomet vuông';

  @override
  String get unitMilliliterName => 'Mililit';

  @override
  String get unitLiterName => 'Lít';

  @override
  String get unitCubicMeterName => 'Mét khối';

  @override
  String get unitGallonName => 'Gallon';

  @override
  String get presetFreezing => 'Đóng băng';

  @override
  String get presetRoomTemp => 'Phòng mát';

  @override
  String get presetBodyTemp => 'Thân nhiệt';

  @override
  String get presetBoiling => 'Nước sôi';

  @override
  String get fromUnitLabel => 'Từ đơn vị';

  @override
  String get toUnitLabel => 'Sang đơn vị';

  @override
  String get swapUnitsTooltip => 'Đảo chiều đơn vị';

  @override
  String inputValueLabel(String unitName) {
    return 'Nhập giá trị ($unitName)';
  }

  @override
  String get inputValueHint => 'Ví dụ: 37';

  @override
  String get clearValueTooltip => 'Xóa giá trị';

  @override
  String get invalidValueTitle => 'Giá trị chưa hợp lệ';

  @override
  String get invalidValueHint =>
      'Vui lòng kiểm tra lại giá trị ở ô nhập phía trên.';

  @override
  String resultLabel(String unitName) {
    return 'Kết quả ($unitName)';
  }

  @override
  String get emptyResultPrompt => 'Nhập giá trị ở trên để xem kết quả ngay';

  @override
  String get copyResultTooltip => 'Sao chép kết quả';

  @override
  String get copyExpressionTooltip => 'Sao chép cả phép đổi';

  @override
  String get saveHistoryTooltip => 'Lưu vào lịch sử';

  @override
  String formulaLabel(String formula) {
    return 'Công thức: $formula';
  }

  @override
  String get quickCompareHeader => 'Quy đổi nhanh các đơn vị khác';

  @override
  String get quickPresetsHeader => 'Mốc tham khảo nhanh';

  @override
  String get recentHistoryHeader => 'Lịch sử gần đây';

  @override
  String get clearAllButton => 'Xóa tất cả';

  @override
  String get clearUnpinnedButton => 'Xóa chưa ghim';

  @override
  String get historySearchHint => 'Tìm trong lịch sử...';

  @override
  String get historyFilterAll => 'Tất cả';

  @override
  String get historyFilterPinned => 'Đã ghim';

  @override
  String get emptyHistoryMessage =>
      'Chưa có lịch sử. Nhấn biểu tượng lưu (hoặc Done trên bàn phím) để lưu phép chuyển đổi.';

  @override
  String get emptyFilteredHistoryMessage => 'Không có mục lịch sử phù hợp.';

  @override
  String pinHistoryItemTooltip(String summary) {
    return 'Ghim $summary';
  }

  @override
  String unpinHistoryItemTooltip(String summary) {
    return 'Bỏ ghim $summary';
  }

  @override
  String copyHistoryItemTooltip(String summary) {
    return 'Sao chép $summary';
  }

  @override
  String deleteHistoryItemTooltip(String summary) {
    return 'Xóa mục $summary';
  }

  @override
  String copiedFeedback(String value) {
    return 'Đã sao chép: $value';
  }

  @override
  String get savedToHistoryFeedback => 'Đã lưu vào lịch sử';

  @override
  String get deletedHistoryFeedback => 'Đã xóa khỏi lịch sử';

  @override
  String get clearedHistoryFeedback => 'Đã xóa lịch sử';

  @override
  String get undoAction => 'Hoàn tác';

  @override
  String get errorInvalidNumber => 'Vui lòng nhập một số hợp lệ';

  @override
  String get errorOverflow => 'Giá trị quá lớn, vượt quá giới hạn tính toán';

  @override
  String errorNegativeNotAllowed(String category) {
    return '$category không thể là số âm';
  }

  @override
  String errorUnsupportedUnit(String category) {
    return 'Đơn vị $category không được hỗ trợ';
  }

  @override
  String get errorBelowAbsoluteZeroCelsius =>
      'Nhiệt độ không thể thấp hơn -273.15 °C (độ không tuyệt đối)';

  @override
  String get errorBelowAbsoluteZeroFahrenheit =>
      'Nhiệt độ không thể thấp hơn -459.67 °F (độ không tuyệt đối)';

  @override
  String get errorBelowAbsoluteZeroKelvin =>
      'Nhiệt độ Kelvin không thể nhỏ hơn 0 K';

  @override
  String get errorBelowAbsoluteZeroGeneric =>
      'Nhiệt độ thấp hơn độ không tuyệt đối';
}
