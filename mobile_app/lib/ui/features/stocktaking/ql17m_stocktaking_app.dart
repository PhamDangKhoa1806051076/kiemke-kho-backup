import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/ql17m_theme.dart';
import 'package:stocktaking_app/ui/features/stocktaking/models/stocktaking_models.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m01_login_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m02_change_password_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m03_sessions_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m04_scanner_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m07_offline_sync_screen.dart';
import 'package:stocktaking_app/ui/features/stocktaking/views/m08_chatbot_screen.dart';

enum MobileRoute { login, changePassword, sessions, scanner, offlineSync, chatbot }

class Ql17mStocktakingApp extends StatefulWidget {
  const Ql17mStocktakingApp({super.key, this.initialRoute = MobileRoute.login});

  final MobileRoute initialRoute;

  @override
  State<Ql17mStocktakingApp> createState() => _Ql17mStocktakingAppState();
}

class _Ql17mStocktakingAppState extends State<Ql17mStocktakingApp> {
  late MobileRoute _route;
  bool _isOnline = true;
  int _pendingSyncCount = 12;
  StocktakingSession _activeSession = kInitialSessions.first;

  @override
  void initState() {
    super.initState();
    _route = widget.initialRoute;
  }

  void _go(MobileRoute target) {
    setState(() {
      _route = target;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kiểm Kê Kho QL17-M',
      debugShowCheckedModeBanner: false,
      theme: buildQl17mTheme(),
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
        return M03SessionsScreen(
          isOnline: _isOnline,
          pendingSyncCount: _pendingSyncCount,
          onToggleOnline: () {
            setState(() {
              _isOnline = !_isOnline;
            });
          },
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
      case MobileRoute.scanner:
        return M04ScannerScreen(
          session: _activeSession,
          isOnline: _isOnline,
          onBack: () => _go(MobileRoute.sessions),
          onOpenSyncQueue: () => _go(MobileRoute.offlineSync),
          onRecordSaved: () {
            if (!_isOnline) {
              setState(() {
                _pendingSyncCount += 1;
              });
            }
          },
        );
      case MobileRoute.offlineSync:
        return M07OfflineSyncScreen(
          isOnline: _isOnline,
          onBack: () => _go(MobileRoute.sessions),
          onSynced: () {
            setState(() {
              _isOnline = true;
              _pendingSyncCount = 0;
            });
          },
        );
      case MobileRoute.chatbot:
        return M08ChatbotScreen(
          onBack: () => _go(MobileRoute.sessions),
        );
    }
  }
}
