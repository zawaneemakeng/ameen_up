import 'dart:async';
import 'package:ameenx/core/deeplink/deep_link_service.dart';
import 'package:ameenx/core/network/connection_error_dialog.dart';
import 'package:ameenx/core/network/connection_error_kind.dart';
import 'package:ameenx/core/network/server_unreachable_interceptor.dart';
import 'package:ameenx/core/router/app_routes.dart';
import 'package:ameenx/core/theme/app_theme.dart';

import 'package:flutter/material.dart';
import 'package:ameenx/core/update/force_update_gate.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'core/di/injection.dart';
import 'core/network/session_expired_notifier.dart';
import 'core/router/app_router.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  StreamSubscription<SessionExpiredReason>? _sessionExpiredSub;
  StreamSubscription<void>? _serverUnreachableSub;

  bool _isConnectionDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _sessionExpiredSub = getIt<SessionExpiredNotifier>().onSessionExpired.listen((
      reason,
    ) async {
      // ใช้ clearSession() ตัวเดียวกับ logout — ล้าง token + biometric ครบในที่เดียว
      await getIt<AuthRepository>().clearSession();
      appRouter.go(
        AppRoutes.verifyIdentity,
        extra: {'wasKickedOut': true, 'kickedOutReason': reason},
      );
    });

    unawaited(getIt<DeepLinkService>().start());

    _serverUnreachableSub = getIt<ServerUnreachableNotifier>()
        .onServerUnreachable
        .listen(_showConnectionErrorDialogOnce);
  }

  void _showConnectionErrorDialogOnce(ConnectionErrorKind kind) {
    if (_isConnectionDialogShowing) return;

    final dialogContext = appRouter.routerDelegate.navigatorKey.currentContext;
    if (dialogContext == null) return;

    _isConnectionDialogShowing = true;
    showConnectionErrorDialog(
      dialogContext,
      kind: kind,
    ).whenComplete(() => _isConnectionDialogShowing = false);
  }

  @override
  void dispose() {
    _sessionExpiredSub?.cancel();
    _serverUnreachableSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      // minTextAdapt: true,
      // splitScreenMode: true,
      child: MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.0)),
        child: MaterialApp.router(
          title: 'AmeenX',
          theme: AppTheme.lightTheme(),
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          // ครอบทุกหน้าด้วยตัวบังคับอัปเดต
          // ⚠️ builder ถูกเรียก "เหนือ" Router จึงไม่มี Navigator เป็น ancestor
          // ForceUpdateGate เลยต้องเปิด sheet ผ่าน navigatorKey ของ appRouter เอง
          builder: (context, child) =>
              ForceUpdateGate(child: child ?? const SizedBox.shrink()),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('th', 'TH')],
        ),
      ),
    );
  }
}
