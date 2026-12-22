import 'package:flutter/foundation.dart';
import 'package:stocktaking_app/ui/features/stocktaking/domain/stocktaking_repository.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

/// Holds reactive UI state for QL17-M stocktaking flows, keeping widgets thin (SRP).
final class StocktakingController extends ChangeNotifier {
  StocktakingController({required StocktakingRepository repository})
      : _repository = repository,
        _sessions = repository.getSessions(),
        _syncRecords = repository.getSyncRecords() {
    _rebuildSessionBuckets();
  }

  final StocktakingRepository _repository;

  List<StocktakingSession> _sessions;
  List<StocktakingSession> _activeSessions = const <StocktakingSession>[];
  List<StocktakingSession> _upcomingSessions = const <StocktakingSession>[];
  List<StocktakingSession> _submittedSessions = const <StocktakingSession>[];

  List<OfflineSyncRecord> _syncRecords;
  final List<ChatBubbleData> _chatMessages = <ChatBubbleData>[
    const ChatBubbleData(
      isUser: false,
      text:
          'Xin chào An 👋 Mình có thể hướng dẫn quy trình kiểm kê, xử lý mã mờ/rách, hàng lỗi, thừa/thiếu và quy trình duyệt chênh lệch.',
    ),
    const ChatBubbleData(
      isUser: true,
      text: 'Mã vạch bị mờ, quét mãi không nhận thì làm sao?',
    ),
    const ChatBubbleData(
      isUser: false,
      text:
          'Bạn làm theo 3 bước:\n1. Lau sạch tem, bật đèn flash và giữ máy cách mã 10–15 cm.\n2. Nếu vẫn lỗi, chọn “Nhập mã tay” và gõ mã SKU in trên tem.\n3. Đánh dấu “Tem hỏng” để quản lý in lại tem sau phiên.',
      sourceCitation: 'Nguồn: SOP-KK-03, mục 4.2',
      showFeedback: true,
    ),
  ];

  bool _isOnline = true;
  bool _isSyncing = false;
  int _pendingSyncBadgeCount = 12;
  int _lastScannedQty = 24;
  bool _disposed = false;

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
  int get pendingSyncBadgeCount => _pendingSyncBadgeCount;
  int get lastScannedQty => _lastScannedQty;

  List<StocktakingSession> get sessions => _sessions;
  List<OfflineSyncRecord> get offlineRecords =>
      List<OfflineSyncRecord>.unmodifiable(_syncRecords);
  int get unsyncedRecordCount =>
      _syncRecords.where((OfflineSyncRecord r) => !r.synced).length;
  List<ChatBubbleData> get chatMessages =>
      List<ChatBubbleData>.unmodifiable(_chatMessages);

  List<StocktakingSession> sessionsForPhase(SessionPhase phase) {
    return switch (phase) {
      SessionPhase.active => _activeSessions,
      SessionPhase.upcoming => _upcomingSessions,
      SessionPhase.submitted => _submittedSessions,
    };
  }

  void toggleOnline() {
    _isOnline = !_isOnline;
    _safeNotify();
  }

  void recordSingleScan(int qty) {
    _lastScannedQty = qty;
    if (!_isOnline) {
      _pendingSyncBadgeCount += 1;
    }
    _safeNotify();
  }

  void resolveDuplicateAccumulate(int addedQty) {
    _lastScannedQty += addedQty;
    if (!_isOnline) {
      _pendingSyncBadgeCount += 1;
    }
    _safeNotify();
  }

  void resolveDuplicateReplace(int replacedQty) {
    _lastScannedQty = replacedQty;
    if (!_isOnline) {
      _pendingSyncBadgeCount += 1;
    }
    _safeNotify();
  }

  Future<void> syncNow() async {
    if (_isSyncing) return;
    _isSyncing = true;
    _safeNotify();

    try {
      final List<OfflineSyncRecord> updated =
          await _repository.syncPendingRecords(_syncRecords);
      if (_disposed) return;
      _syncRecords = updated;
      _isOnline = true;
      _pendingSyncBadgeCount = 0;
    } finally {
      _isSyncing = false;
      _safeNotify();
    }
  }

  void sendChatPrompt(String rawText) {
    final String trimmed = rawText.trim();
    if (trimmed.isEmpty) return;
    _chatMessages.add(ChatBubbleData(isUser: true, text: trimmed));
    _chatMessages.add(_repository.buildChatbotReply(trimmed));
    _safeNotify();
  }

  void refreshSessions() {
    _sessions = _repository.getSessions();
    _rebuildSessionBuckets();
    _safeNotify();
  }

  void _rebuildSessionBuckets() {
    _activeSessions = List<StocktakingSession>.unmodifiable(
      _sessions.where((StocktakingSession s) => s.phase == SessionPhase.active),
    );
    _upcomingSessions = List<StocktakingSession>.unmodifiable(
      _sessions
          .where((StocktakingSession s) => s.phase == SessionPhase.upcoming),
    );
    _submittedSessions = List<StocktakingSession>.unmodifiable(
      _sessions
          .where((StocktakingSession s) => s.phase == SessionPhase.submitted),
    );
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
