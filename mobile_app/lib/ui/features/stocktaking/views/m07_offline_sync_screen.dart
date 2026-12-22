import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';
import 'package:stocktaking_app/ui/features/stocktaking/widgets/stocktaking_common.dart';

class M07OfflineSyncScreen extends StatelessWidget {
  const M07OfflineSyncScreen({
    super.key,
    required this.records,
    required this.isSyncing,
    required this.onBack,
    required this.onSyncNow,
  });

  final List<OfflineSyncRecord> records;
  final bool isSyncing;
  final VoidCallback onBack;
  final VoidCallback onSyncNow;

  @override
  Widget build(BuildContext context) {
    final bool allSynced =
        records.every((OfflineSyncRecord record) => record.synced);

    return Scaffold(
      backgroundColor: Ql17mColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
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
            child: StatusBadge(
              icon: allSynced ? Icons.wifi_rounded : Icons.wifi_off_rounded,
              label: allSynced ? 'Online' : 'Offline',
              foregroundColor:
                  allSynced ? Ql17mColors.matchGreen : Ql17mColors.deficitRed,
              backgroundColor: allSynced
                  ? Ql17mColors.matchGreenBg
                  : Ql17mColors.deficitRedBg,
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
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length + 1,
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _SyncSummaryHeader(allSynced: allSynced),
                  );
                }
                final OfflineSyncRecord record = records[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RepaintBoundary(
                    child: _SyncRecordTile(record: record),
                  ),
                );
              },
            ),
          ),
          Container(
            color: Ql17mColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: SafeArea(
              top: false,
              child: Column(
                children: <Widget>[
                  Ql17mPrimaryButton(
                    label: isSyncing ? 'Đang đồng bộ…' : 'Thử đồng bộ ngay',
                    leadingIcon: Icons.sync_rounded,
                    onPressed: isSyncing ? null : onSyncNow,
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

class _SyncSummaryHeader extends StatelessWidget {
  const _SyncSummaryHeader({required this.allSynced});

  final bool allSynced;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
      ],
    );
  }
}

class _SyncRecordTile extends StatelessWidget {
  const _SyncRecordTile({required this.record});

  final OfflineSyncRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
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
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Ql17mColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  record.detail,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Ql17mColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(
            icon: record.synced ? Icons.check_rounded : Icons.schedule_rounded,
            label: record.synced ? 'Đã đồng bộ' : 'Chờ gửi',
            foregroundColor: record.synced
                ? Ql17mColors.matchGreen
                : Ql17mColors.warningAmber,
            backgroundColor: record.synced
                ? Ql17mColors.matchGreenBg
                : Ql17mColors.warningAmberBg,
          ),
        ],
      ),
    );
  }
}
