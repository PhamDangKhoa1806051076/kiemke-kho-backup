import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/features/stocktaking/ql17m_stocktaking_app.dart';

void main() {
  testWidgets('M01 -> M02 -> M03 -> M04 -> M05 -> M06 flow renders and navigates', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const Ql17mStocktakingApp());

    // M01 Login
    expect(find.text('Kiểm Kê Kho QL17-M'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsWidgets);

    // Navigate to M02 via Quên mật khẩu?
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();
    expect(find.text('Đổi mật khẩu'), findsOneWidget);
    expect(find.text('Cập nhật mật khẩu'), findsOneWidget);

    // Return to M01 then sign in to M03
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // M03 Sessions
    expect(find.text('Xin chào, Nguyễn Văn An'), findsOneWidget);
    expect(find.text('PKK-2026-1215'), findsOneWidget);

    // Open M04 Scanner
    await tester.tap(find.text('Tiếp tục quét').first);
    await tester.pumpAndSettle();
    expect(find.text('Chạm để quét'), findsOneWidget);

    // Open M05 Quantity Sheet
    await tester.tap(find.text('Sửa'));
    await tester.pumpAndSettle();
    expect(find.text('Số lượng thực tế'), findsOneWidget);
    expect(find.text('Lưu & quét tiếp'), findsOneWidget);

    // Save opens M06 Duplicate Alert
    await tester.tap(find.text('Lưu & quét tiếp'));
    await tester.pumpAndSettle();
    expect(find.text('Mã hàng này đã được quét trong phiên'), findsOneWidget);
    await tester.tap(find.text('Hủy lần quét này'));
    await tester.pumpAndSettle();
  });

  testWidgets('M07 Offline Sync renders properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const Ql17mStocktakingApp(initialRoute: MobileRoute.offlineSync),
    );
    expect(find.text('Hàng chờ đồng bộ'), findsOneWidget);
    expect(find.text('Thử đồng bộ ngay'), findsOneWidget);
  });

  testWidgets('M08 Chatbot AI renders properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const Ql17mStocktakingApp(initialRoute: MobileRoute.chatbot),
    );
    expect(find.text('Trợ lý AI Kiểm kê'), findsOneWidget);
    expect(find.text('Nguồn: SOP-KK-03, mục 4.2'), findsOneWidget);
  });
}
