enum SessionPhase { active, upcoming, submitted }

class StocktakingSession {
  const StocktakingSession({
    required this.code,
    required this.title,
    required this.locationLabel,
    required this.deadlineLabel,
    required this.scannedCount,
    required this.totalCount,
    required this.phase,
  });

  final String code;
  final String title;
  final String locationLabel;
  final String deadlineLabel;
  final int scannedCount;
  final int totalCount;
  final SessionPhase phase;

  int get progressPercent =>
      totalCount == 0 ? 0 : ((scannedCount / totalCount) * 100).round();
}

class OfflineSyncRecord {
  const OfflineSyncRecord({
    required this.id,
    required this.productName,
    required this.detail,
    required this.synced,
  });

  final String id;
  final String productName;
  final String detail;
  final bool synced;
}

class ChatBubbleData {
  const ChatBubbleData({
    required this.isUser,
    required this.text,
    this.sourceCitation,
    this.showFeedback = false,
  });

  final bool isUser;
  final String text;
  final String? sourceCitation;
  final bool showFeedback;
}

const List<StocktakingSession> kInitialSessions = <StocktakingSession>[
  StocktakingSession(
    code: 'PKK-2026-1215',
    title: 'Kiểm kê định kỳ – Khu A (Kệ A1–A6)',
    locationLabel: 'Khu A · 6 kệ',
    deadlineLabel: 'Hạn 17:00 hôm nay',
    scannedCount: 128,
    totalCount: 240,
    phase: SessionPhase.active,
  ),
  StocktakingSession(
    code: 'PKK-2026-1216',
    title: 'Kiểm đột xuất – Nhóm Đồ uống',
    locationLabel: 'Khu B · B2',
    deadlineLabel: 'Hạn 12:00 hôm nay',
    scannedCount: 40,
    totalCount: 60,
    phase: SessionPhase.active,
  ),
  StocktakingSession(
    code: 'PKK-2026-1220',
    title: 'Kiểm kê khu C – Kệ C1–C4',
    locationLabel: 'Khu C · 4 kệ',
    deadlineLabel: 'Bắt đầu 08:00 13/12',
    scannedCount: 0,
    totalCount: 180,
    phase: SessionPhase.upcoming,
  ),
  StocktakingSession(
    code: 'PKK-2026-1210',
    title: 'Kiểm kê khu A – Đợt đầu tháng 12',
    locationLabel: 'Khu A · 6 kệ',
    deadlineLabel: 'Đã nộp 10/12',
    scannedCount: 240,
    totalCount: 240,
    phase: SessionPhase.submitted,
  ),
];

const List<OfflineSyncRecord> kInitialSyncRecords = <OfflineSyncRecord>[
  OfflineSyncRecord(
    id: 's1',
    productName: 'Bánh quy Cosy 168g',
    detail: 'BQ-CS168 · 36 hộp · 10:51',
    synced: false,
  ),
  OfflineSyncRecord(
    id: 's2',
    productName: 'Mì Hảo Hảo tôm chua cay',
    detail: 'MI-HH75 · 120 gói · 10:49',
    synced: false,
  ),
  OfflineSyncRecord(
    id: 's3',
    productName: 'Nước suối Aqua 500ml',
    detail: 'NU-AQ500 · 36 chai · cộng dồn · 10:47',
    synced: false,
  ),
  OfflineSyncRecord(
    id: 's4',
    productName: 'Sữa TH true milk 180ml',
    detail: 'SU-TH180 · 48 hộp · 10:37',
    synced: true,
  ),
];
