import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';
import 'package:stocktaking_app/ui/features/stocktaking/widgets/stocktaking_common.dart';

class M03SessionsScreen extends StatefulWidget {
  const M03SessionsScreen({
    super.key,
    required this.isOnline,
    required this.pendingSyncCount,
    required this.activeSessions,
    required this.upcomingSessions,
    required this.submittedSessions,
    required this.onToggleOnline,
    required this.onOpenScanner,
    required this.onOpenSyncQueue,
    required this.onOpenChatbot,
    required this.onOpenChangePassword,
    required this.onLogout,
  });

  final bool isOnline;
  final int pendingSyncCount;
  final List<StocktakingSession> activeSessions;
  final List<StocktakingSession> upcomingSessions;
  final List<StocktakingSession> submittedSessions;
  final VoidCallback onToggleOnline;
  final ValueChanged<StocktakingSession> onOpenScanner;
  final VoidCallback onOpenSyncQueue;
  final VoidCallback onOpenChatbot;
  final VoidCallback onOpenChangePassword;
  final VoidCallback onLogout;

  @override
  State<M03SessionsScreen> createState() => _M03SessionsScreenState();
}

class _M03SessionsScreenState extends State<M03SessionsScreen> {
  SessionPhase _selectedPhase = SessionPhase.active;

  List<StocktakingSession> get _visibleSessions => switch (_selectedPhase) {
        SessionPhase.active => widget.activeSessions,
        SessionPhase.upcoming => widget.upcomingSessions,
        SessionPhase.submitted => widget.submittedSessions,
      };

  @override
  Widget build(BuildContext context) {
    final List<StocktakingSession> visibleSessions = _visibleSessions;

    return Scaffold(
      backgroundColor: Ql17mColors.background,
      body: Column(
        children: <Widget>[
          _SessionsHeader(
            isOnline: widget.isOnline,
            pendingSyncCount: widget.pendingSyncCount,
            onToggleOnline: widget.onToggleOnline,
            onOpenSyncQueue: widget.onOpenSyncQueue,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Ql17mColors.border,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  _SegmentTab(
                    label: 'Đang kiểm (${widget.activeSessions.length})',
                    selected: _selectedPhase == SessionPhase.active,
                    onTap: () {
                      setState(() {
                        _selectedPhase = SessionPhase.active;
                      });
                    },
                  ),
                  _SegmentTab(
                    label: 'Sắp tới (${widget.upcomingSessions.length})',
                    selected: _selectedPhase == SessionPhase.upcoming,
                    onTap: () {
                      setState(() {
                        _selectedPhase = SessionPhase.upcoming;
                      });
                    },
                  ),
                  _SegmentTab(
                    label: 'Đã nộp',
                    selected: _selectedPhase == SessionPhase.submitted,
                    onTap: () {
                      setState(() {
                        _selectedPhase = SessionPhase.submitted;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: visibleSessions.length,
              itemBuilder: (BuildContext context, int index) {
                final StocktakingSession session = visibleSessions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: RepaintBoundary(
                    child: _SessionCard(
                      session: session,
                      onContinueScan: () => widget.onOpenScanner(session),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: 68,
        height: 68,
        child: FloatingActionButton(
          onPressed: () {
            if (widget.activeSessions.isNotEmpty) {
              widget.onOpenScanner(widget.activeSessions.first);
            }
          },
          backgroundColor: Ql17mColors.primary,
          elevation: 4,
          shape: const CircleBorder(
            side: BorderSide(color: Colors.white, width: 4),
          ),
          child: const Icon(
            Icons.qr_code_scanner_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 72,
        color: Ql17mColors.surface,
        elevation: 8,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _BottomNavItem(
                icon: Icons.list_alt_rounded,
                label: 'Phiên',
                active: true,
                onTap: () {},
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.history_rounded,
                label: 'Lịch sử',
                active: false,
                onTap: widget.onOpenSyncQueue,
              ),
            ),
            const SizedBox(width: 56),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.smart_toy_outlined,
                label: 'Trợ lý AI',
                active: false,
                onTap: widget.onOpenChatbot,
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.person_outline_rounded,
                label: 'Tài khoản',
                active: false,
                onTap: () => _showAccountMenu(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                  leading: const Icon(
                    Icons.lock_reset_rounded,
                    color: Ql17mColors.primary,
                  ),
                  title: const Text('Đổi mật khẩu (M02)'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    widget.onOpenChangePassword();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.cloud_off_rounded,
                    color: Ql17mColors.warningAmber,
                  ),
                  title: const Text('Hàng chờ đồng bộ Offline (M07)'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    widget.onOpenSyncQueue();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Ql17mColors.deficitRed,
                  ),
                  title: const Text('Đăng xuất (M01)'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    widget.onLogout();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SessionsHeader extends StatelessWidget {
  const _SessionsHeader({
    required this.isOnline,
    required this.pendingSyncCount,
    required this.onToggleOnline,
    required this.onOpenSyncQueue,
  });

  final bool isOnline;
  final int pendingSyncCount;
  final VoidCallback onToggleOnline;
  final VoidCallback onOpenSyncQueue;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Ql17mColors.primary,
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 14,
        16,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Ql17mColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text(
                  'A',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Ql17mColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Xin chào, Nguyễn Văn An',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Nhân viên kho · Kho Tân Bình',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: Ql17mColors.primaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onOpenSyncQueue,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                ),
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onToggleOnline,
            child: StatusBadge(
              icon: isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
              label: isOnline
                  ? 'Online · Đã đồng bộ lúc 10:42'
                  : 'Offline · $pendingSyncCount bản ghi chờ đồng bộ',
              foregroundColor:
                  isOnline ? Ql17mColors.matchGreen : Ql17mColors.warningAmber,
              backgroundColor:
                  isOnline ? Colors.white : Ql17mColors.warningAmberBg,
            ),
          ),
          const SizedBox(height: 14),
          const Row(
            children: <Widget>[
              Expanded(child: _HeaderKpiTile(value: '3', label: 'Được giao')),
              SizedBox(width: 8),
              Expanded(child: _HeaderKpiTile(value: '2', label: 'Đang kiểm')),
              SizedBox(width: 8),
              Expanded(child: _HeaderKpiTile(value: '5', label: 'Đã nộp')),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderKpiTile extends StatelessWidget {
  const _HeaderKpiTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Ql17mColors.primaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Ql17mColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color:
                  selected ? Ql17mColors.primary : Ql17mColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.onContinueScan});

  final StocktakingSession session;
  final VoidCallback onContinueScan;

  @override
  Widget build(BuildContext context) {
    final bool isActive = session.phase == SessionPhase.active;
    final bool isUpcoming = session.phase == SessionPhase.upcoming;

    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  session.code,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Ql17mColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(
                label: isActive
                    ? 'Đang kiểm kê'
                    : isUpcoming
                        ? 'Sắp tới'
                        : 'Đã nộp',
                foregroundColor: isActive
                    ? Ql17mColors.surplusBlue
                    : isUpcoming
                        ? Ql17mColors.warningAmber
                        : Ql17mColors.matchGreen,
                backgroundColor: isActive
                    ? Ql17mColors.surplusBlueBg
                    : isUpcoming
                        ? Ql17mColors.warningAmberBg
                        : Ql17mColors.matchGreenBg,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            session.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Ql17mColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: Ql17mColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.locationLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: Ql17mColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.deadlineLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Ql17mColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${session.scannedCount}/${session.totalCount} mã SKU',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Ql17mColors.textPrimary,
                ),
              ),
              Text(
                '${session.progressPercent}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Ql17mColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: session.totalCount == 0
                  ? 0
                  : session.scannedCount / session.totalCount,
              minHeight: 8,
              backgroundColor: Ql17mColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Ql17mColors.primary,
              ),
            ),
          ),
          if (isActive) ...<Widget>[
            const SizedBox(height: 12),
            Ql17mPrimaryButton(
              label: 'Tiếp tục quét',
              leadingIcon: Icons.qr_code_scanner_rounded,
              height: 44,
              onPressed: onContinueScan,
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = active ? Ql17mColors.primary : Ql17mColors.textMuted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
