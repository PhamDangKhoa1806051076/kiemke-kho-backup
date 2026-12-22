import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';

class M06DuplicateDialog extends StatelessWidget {
  const M06DuplicateDialog({
    super.key,
    required this.previousQty,
    required this.newQty,
    required this.onAccumulate,
    required this.onReplace,
  });

  final int previousQty;
  final int newQty;
  final VoidCallback onAccumulate;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final int sumQty = previousQty + newQty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Ql17mColors.warningAmber,
            borderRadius: BorderRadius.circular(999),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.notifications_active_rounded,
                size: 14,
                color: Colors.white,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Rung + âm báo khi phát hiện trùng',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Ql17mColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Ql17mColors.warningAmberBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 30,
                  color: Ql17mColors.warningAmber,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Mã hàng này đã được quét trong phiên',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Ql17mColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Nước suối Aqua 500ml (NU-AQ500) đã có số liệu tại kệ A2-03. Chọn cách xử lý:',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Ql17mColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Ql17mColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Lần trước',
                            style: TextStyle(
                              fontSize: 12,
                              color: Ql17mColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$previousQty chai',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Ql17mColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '10:42 · Nguyễn Văn An',
                            style: TextStyle(
                              fontSize: 11,
                              color: Ql17mColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Ql17mColors.primaryLight.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Ql17mColors.primary),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Lần quét này',
                            style: TextStyle(
                              fontSize: 12,
                              color: Ql17mColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$newQty chai',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Ql17mColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '10:51 · Kệ A2-03',
                            style: TextStyle(
                              fontSize: 11,
                              color: Ql17mColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onAccumulate();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Ql17mColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                  label: Text(
                    'Cộng dồn → $sumQty chai',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onReplace();
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Ql17mColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.sync_rounded, color: Ql17mColors.primary),
                  label: Text(
                    'Kiểm lại – thay bằng $newQty chai',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Ql17mColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Hủy lần quét này',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Ql17mColors.deficitRed,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                children: <Widget>[
                  Icon(
                    Icons.history_rounded,
                    size: 14,
                    color: Ql17mColors.textSecondary,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Mọi lựa chọn được lưu vết: người, thời điểm, SL trước/sau',
                      style: TextStyle(
                        fontSize: 11,
                        color: Ql17mColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
