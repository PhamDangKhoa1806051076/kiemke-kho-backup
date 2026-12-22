import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/controllers/stocktaking_controller.dart';
import 'package:stocktaking_app/ui/features/stocktaking/data/in_memory_stocktaking_repository.dart';
import 'package:stocktaking_app/ui/features/stocktaking/domain/stocktaking_repository.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m01_login_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m02_change_password_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m03_sessions_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m04_scanner_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m07_offline_sync_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m08_chatbot_screen.dart';

enum MobileRoute { login, changePassword, sessions, scanner, offlineSync, chatbot }

class Ql17mStocktakingApp extends StatefulWidget {
  const Ql17mStocktakingApp({
    super.key,
    this.initialRoute = MobileRoute.login,
    this.repository,
  });

  final MobileRoute initialRoute;
  final StocktakingRepository? repository;

  @override
  State<Ql17mStocktakingApp> createState() => _Ql17mStocktakingAppState();
}

class _Ql17mStocktakingAppState extends State<Ql17mStocktakingApp> {
  static final ThemeData _appTheme = buildQl17mTheme();

  late final StocktakingController _controller;
  late MobileRoute _route;
  late StocktakingSession _activeSession;

  @override
  void initState() {
    super.initState();
    _controller = StocktakingController(
      repository: widget.repository ?? const InMemoryStocktakingRepository(),
    );
    _route = widget.initialRoute;
    _activeSession = _controller.sessions.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(MobileRoute target) {
    if (_route == target) return;
    setState(() {
      _route = target;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiểm Kê Kho QL17-M',
      debugShowCheckedModeBanner: false,
      theme: _appTheme,
      home: _buildCurrentScreen(),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_route) {
      case MobileRoute.login:
        return M01LoginScreen(
          onLoginSuccess: () => _go(MobileRoute.sessions),
          onForgotPassword: () => _go(MobileRoute.changePassword),
        );
      case MobileRoute.changePassword:
        return M02ChangePasswordScreen(
          onBack: () => _go(MobileRoute.login),
          onUpdated: () => _go(MobileRoute.sessions),
        );
      case MobileRoute.sessions:
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            return M03SessionsScreen(
              isOnline: _controller.isOnline,
              pendingSyncCount: _controller.pendingSyncBadgeCount,
              activeSessions: _controller.sessionsForPhase(SessionPhase.active),
              upcomingSessions:
                  _controller.sessionsForPhase(SessionPhase.upcoming),
              submittedSessions:
                  _controller.sessionsForPhase(SessionPhase.submitted),
              onToggleOnline: _controller.toggleOnline,
              onOpenScanner: (StocktakingSession session) {
                setState(() {
                  _activeSession = session;
                  _route = MobileRoute.scanner;
                });
              },
              onOpenSyncQueue: () => _go(MobileRoute.offlineSync),
              onOpenChatbot: () => _go(MobileRoute.chatbot),
              onOpenChangePassword: () => _go(MobileRoute.changePassword),
              onLogout: () => _go(MobileRoute.login),
            );
          },
        );
      case MobileRoute.scanner:
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            return M04ScannerScreen(
              session: _activeSession,
              isOnline: _controller.isOnline,
              lastQty: _controller.lastScannedQty,
              onBack: () => _go(MobileRoute.sessions),
              onOpenSyncQueue: () => _go(MobileRoute.offlineSync),
              onSingleScan: _controller.recordSingleScan,
              onAccumulate: _controller.resolveDuplicateAccumulate,
              onReplace: _controller.resolveDuplicateReplace,
            );
          },
        );
      case MobileRoute.offlineSync:
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            return M07OfflineSyncScreen(
              records: _controller.offlineRecords,
              isSyncing: _controller.isSyncing,
              onBack: () => _go(MobileRoute.sessions),
              onSyncNow: _controller.syncNow,
            );
          },
        );
      case MobileRoute.chatbot:
        return ListenableBuilder(
          listenable: _controller,
          builder: (BuildContext context, _) {
            return M08ChatbotScreen(
              messages: _controller.chatMessages,
              onSendPrompt: _controller.sendChatPrompt,
              onBack: () => _go(MobileRoute.sessions),
            );
          },
        );
    }
  }
}
