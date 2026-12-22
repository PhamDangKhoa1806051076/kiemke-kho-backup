import 'package:stocktaking_app/ui/features/stocktaking/domain/stocktaking_repository.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

/// In-memory default repository used for offline/MVP preview without blocking startup.
final class InMemoryStocktakingRepository implements StocktakingRepository {
  const InMemoryStocktakingRepository({
    this.syncDelay = const Duration(milliseconds: 300),
  });

  final Duration syncDelay;

  @override
  List<StocktakingSession> getSessions() =>
      List<StocktakingSession>.unmodifiable(kInitialSessions);

  @override
  List<OfflineSyncRecord> getSyncRecords() =>
      List<OfflineSyncRecord>.unmodifiable(kInitialSyncRecords);

  @override
  Future<List<OfflineSyncRecord>> syncPendingRecords(
    List<OfflineSyncRecord> current,
  ) async {
    if (syncDelay > Duration.zero) {
      await Future<void>.delayed(syncDelay);
    }
    return current
        .map(
          (OfflineSyncRecord record) => OfflineSyncRecord(
            id: record.id,
            productName: record.productName,
            detail: record.detail,
            synced: true,
          ),
        )
        .toList(growable: false);
  }

  @override
  ChatBubbleData buildChatbotReply(String prompt) {
    final String lower = prompt.toLowerCase();
    if (lower.contains('lỗi') || lower.contains('hỏng')) {
      return const ChatBubbleData(
        isUser: false,
        text:
            'Khi phát hiện hàng lỗi/hỏng: Tại màn hình nhập số lượng (M05), bấm nút “Hàng lỗi” để tách riêng ghi nhận và báo Quản lý kho xử lý.',
        sourceCitation: 'Nguồn: SOP-KK-03, mục 5.1',
        showFeedback: true,
      );
    }
    if (lower.contains('trùng')) {
      return const ChatBubbleData(
        isUser: false,
        text:
            'Khi hệ thống cảnh báo quét trùng (M06): Chọn “Cộng dồn” nếu hàng nằm ở vị trí khác trong cùng kệ, hoặc “Kiểm lại” nếu đếm lại toàn bộ.',
        sourceCitation: 'Nguồn: HDSD App Mobile, mục 3.4',
        showFeedback: true,
      );
    }
    if (lower.contains('duyệt') || lower.contains('chênh lệch')) {
      return const ChatBubbleData(
        isUser: false,
        text:
            'Quy trình duyệt chênh lệch: Nhân viên nộp phiên → Quản lý kho đối chiếu Khớp/Thừa/Thiếu trên Web → Nhập lý do bắt buộc ≥ 20 ký tự để phê duyệt.',
        sourceCitation: 'Nguồn: SOP-KK-05, mục 1.2',
        showFeedback: true,
      );
    }
    return const ChatBubbleData(
      isUser: false,
      text:
          'Theo SOP-KK-01: Bạn chọn phiên kiểm kê được phân công, quét từng kệ và bấm “Lưu & quét tiếp”. Mọi thao tác đều được lưu vết.',
      sourceCitation: 'Nguồn: SOP-KK-01, mục 2.1',
      showFeedback: true,
    );
  }
}
