import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m05_quantity_sheet.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m06_duplicate_dialog.dart';

class M04ScannerScreen extends StatefulWidget {
  const M04ScannerScreen({
    super.key,
    required this.session,
    required this.isOnline,
    required this.onBack,
    required this.onOpenSyncQueue,
    required this.onRecordSaved,
  });

  final StocktakingSession session;
  final bool isOnline;
  final VoidCallback onBack;
  final VoidCallback onOpenSyncQueue;
  final VoidCallback onRecordSaved;

  @override
  State<M04ScannerScreen> createState() => _M04ScannerScreenState();
}

class _M04ScannerScreenState extends State<M04ScannerScreen> {
  bool _flashOn = false;
  int _lastQty = 24;

  Future<void> _openQuantitySheet({required bool triggerDuplicateDemo}) async {
    final int? qty = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const M05QuantitySheet(),
    );

    if (!mounted || qty == null) return;

    if (triggerDuplicateDemo) {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => M06DuplicateDialog(
          previousQty: _lastQty,
          newQty: qty,
          onAccumulate: () {
            setState(() {
              _lastQty += qty;
            });
            widget.onRecordSaved();
          },
          onReplace: () {
            setState(() {
              _lastQty = qty;
            });
            widget.onRecordSaved();
          },
        ),
      );
    } else {
      setState(() {
        _lastQty = qty;
      });
      widget.onRecordSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Ql17mColors.cameraBg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: widget.onBack,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                    ),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        Text(
                          '${widget.session.code.replaceFirst('2026-', '')} · Khu A',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Kệ A2 · Đã quét ${widget.session.scannedCount}/${widget.session.totalCount}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _flashOn = !_flashOn;
                      });
                    },
                    style: IconButton.styleFrom(
                      backgroundColor: _flashOn
                          ? Ql17mColors.warningAmber
                          : Colors.white.withValues(alpha: 0.14),
                    ),
                    icon: Icon(
                      _flashOn ? Icons.flash_on_rounded : Icons.bolt_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Status Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: widget.isOnline
                    ? Ql17mColors.primary.withValues(alpha: 0.35)
                    : Ql17mColors.warningAmber.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: widget.isOnline
                      ? Ql17mColors.primaryLight.withValues(alpha: 0.4)
                      : Ql17mColors.warningAmber,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    widget.isOnline
                        ? Icons.wifi_rounded
                        : Icons.wifi_off_rounded,
                    size: 13,
                    color: widget.isOnline
                        ? Ql17mColors.primaryLight
                        : Ql17mColors.warningAmberBg,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.isOnline ? 'Online' : 'Offline · Lưu SQLite',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Viewfinder
            GestureDetector(
              onTap: () => _openQuantitySheet(triggerDuplicateDemo: false),
              child: Container(
                width: 280,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF2DD4BF),
                    width: 3,
                  ),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    // Simulated Barcode Bars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <int>[4, 2, 6, 2, 3, 2, 3, 5, 3, 2, 2, 4]
                          .map(
                            (int w) => Container(
                              width: w.toDouble(),
                              height: 76,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          )
                          .toList(),
                    ),
                    // Red Laser Scan Line
                    Container(
                      width: 248,
                      height: 2,
                      color: Ql17mColors.deficitRed,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Đưa mã vạch vào giữa khung\nHỗ trợ EAN-13 · Code 128 · QR',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFFCBD5E1),
              ),
            ),

            const Spacer(),

            // Recent Scanned Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Ql17mColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Ql17mColors.matchGreenBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Ql17mColors.matchGreen,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Vừa quét: Nước suối Aqua 500ml',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Ql17mColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'NU-AQ500 · SL $_lastQty · Kệ A2-03 · 10:42',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Ql17mColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          _openQuantitySheet(triggerDuplicateDemo: true),
                      child: const Text(
                        'Sửa',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Ql17mColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Thumb-zone Bottom Controls
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _ScannerActionCircle(
                      icon: Icons.keyboard_alt_outlined,
                      label: 'Nhập mã tay',
                      onTap: () =>
                          _openQuantitySheet(triggerDuplicateDemo: true),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: <Widget>[
                        GestureDetector(
                          onTap: () =>
                              _openQuantitySheet(triggerDuplicateDemo: false),
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: Ql17mColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                            ),
                            child: const Icon(
                              Icons.qr_code_scanner_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Chạm để quét',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _ScannerActionCircle(
                      icon: Icons.list_alt_rounded,
                      label: 'Đã quét',
                      onTap: widget.onOpenSyncQueue,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerActionCircle extends StatelessWidget {
  const _ScannerActionCircle({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
