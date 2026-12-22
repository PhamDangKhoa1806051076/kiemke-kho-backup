import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';

class M07OfflineSyncScreen extends StatefulWidget {
  const M07OfflineSyncScreen({
    super.key,
    required this.isOnline,
    required this.onBack,
    required this.onSynced,
  });

  final bool isOnline;
  final VoidCallback onBack;
  final VoidCallback onSynced;

  @override
  State<M07OfflineSyncScreen> createState() => _M07OfflineSyncScreenState();
}

class _M07OfflineSyncScreenState extends State<M07OfflineSyncScreen> {
  List<OfflineSyncRecord> _records = List<OfflineSyncRecord>.of(
    kInitialSyncRecords,
  );
  bool _syncing = false;

  int get _pendingCount => _records.where((OfflineSyncRecord r) => !r.synced).length;

  Future<void> _syncNow() async {
    setState(() {
      _syncing = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      _syncing = false;
      _records = _records
          .map(
            (OfflineSyncRecord r) => OfflineSyncRecord(
              id: r.id,
              productName: r.productName,
              detail: r.detail,
              synced: true,
            ),
          )
          .toList();
    });
    widget.onSynced();
  }

  @override
  Widget build(BuildContext context) {
    final bool allSynced = _pendingCount == 0;

    return Scaffold(
      backgroundColor: Ql17mColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: const Text(
          'Hàng chờ đồng bộ',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Ql17mColors.textPrimary,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: allSynced
                    ? Ql17mColors.matchGreenBg
                    : Ql17mColors.deficitRedBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    allSynced ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                    size: 13,
                    color: allSynced
                        ? Ql17mColors.matchGreen
                        : Ql17mColors.deficitRed,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    allSynced ? 'Online' : 'Offline',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: allSynced
                          ? Ql17mColors.matchGreen
                          : Ql17mColors.deficitRed,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          if (!allSynced)
            Container(
              width: double.infinity,
              color: Ql17mColors.warningAmberBg,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.wifi_off_rounded,
                    size: 22,
                    color: Ql17mColors.warningAmber,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Mất kết nối mạng trong kho',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF92400E),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Bạn vẫn quét bình thường. Dữ liệu được lưu tạm an toàn trên máy và tự gửi khi có mạng.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Ql17mColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Ql17mColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Ql17mColors.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.cloud_upload_outlined,
                              color: Ql17mColors.primary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  allSynced
                                      ? 'Đã đồng bộ toàn bộ bản ghi'
                                      : '12 bản ghi chờ đồng bộ',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Ql17mColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Lần đồng bộ cuối 10:38 · PKK-1215',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Ql17mColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: <Widget>[
                          Icon(
                            Icons.shield_outlined,
                            size: 14,
                            color: Ql17mColors.matchGreen,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Đã lưu cục bộ (SQLite) – không mất dữ liệu khi tắt app',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Ql17mColors.matchGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bản ghi gần nhất',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Ql17mColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                for (final OfflineSyncRecord record in _records) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Ql17mColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Ql17mColors.border),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                record.productName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Ql17mColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                record.detail,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Ql17mColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: record.synced
                                ? Ql17mColors.matchGreenBg
                                : Ql17mColors.warningAmberBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                record.synced
                                    ? Icons.check_rounded
                                    : Icons.schedule_rounded,
                                size: 12,
                                color: record.synced
                                    ? Ql17mColors.matchGreen
                                    : Ql17mColors.warningAmber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                record.synced ? 'Đã đồng bộ' : 'Chờ gửi',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: record.synced
                                      ? Ql17mColors.matchGreen
                                      : Ql17mColors.warningAmber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          Container(
            color: Ql17mColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: SafeArea(
              top: false,
              child: Column(
                children: <Widget>[
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: _syncing ? null : _syncNow,
                      style: FilledButton.styleFrom(
                        backgroundColor: Ql17mColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.sync_rounded, color: Colors.white),
                      label: Text(
                        _syncing ? 'Đang đồng bộ…' : 'Thử đồng bộ ngay',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tự động thử lại mỗi 30 giây khi phát hiện có mạng',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
