import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/storage/secure_token_storage.dart';
import 'package:ameenx/data/services/auth_service.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../storage/in_memory_session.dart';
import 'session_expired_notifier.dart';

enum _RefreshOutcome { success, sessionDead, transientFailure }

/// แนบ Authorization header ให้ทุก request, refresh token อัตโนมัติเมื่อ 401, และแจ้ง SessionExpiredNotifier เมื่อ refresh token ใช้ไม่ได้จริง
@injectable
class AuthInterceptor extends Interceptor {
  final InMemorySession _session;
  final SessionExpiredNotifier _notifier;

  AuthInterceptor(this._session, this._notifier);

  /// ตั้งจาก DioClient.create() หลังสร้าง Dio เสร็จ (inject ผ่าน constructor ไม่ได้เพราะ circular)
  Dio? _ownerDio;
  void attachDio(Dio dio) => _ownerDio = dio;

  /// กันหลาย request 401 พร้อมกันแล้ว trigger refresh ซ้อนกัน — ใช้ Future เดียวร่วมกัน
  Future<_RefreshOutcome>? _pendingRefresh;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // อนุญาตให้ override header เองต่อ request (เช่น ใช้ step_up_token แทน access_token)
    final hasCustomAuth = options.headers.containsKey('Authorization');
    if (!hasCustomAuth && _session.hasAccessToken) {
      options.headers['Authorization'] = 'Bearer ${_session.accessToken}';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;

    // /auth/refresh, /auth/step-up ไม่ auto-refresh (กัน infinite loop / StepUpBloc แยกจัดการเอง)
    final skipAutoRefresh =
        path.contains('/auth/refresh') || path.contains('/auth/step-up');

    // กันหลุด retry วนซ้ำไม่รู้จบ ถ้า retry แล้วยังโดน 401 อีกรอบ ไม่ retry ซ้ำ
    final alreadyRetried = err.requestOptions.extra['__authRetried'] == true;

    if (statusCode == 401 && !skipAutoRefresh && !alreadyRetried) {
      final outcome = await _ensureRefreshed();

      if (outcome == _RefreshOutcome.success && _ownerDio != null) {
        try {
          final retryOptions = err.requestOptions;
          retryOptions.extra['__authRetried'] = true;
          retryOptions.headers['Authorization'] =
              'Bearer ${_session.accessToken}';
          final response = await _ownerDio!.fetch(retryOptions);
          return handler.resolve(response);
        } catch (_) {
          // retry แล้วยังพังอีก -> ปล่อย error เดิมไปตามปกติด้านล่าง
        }
      } else if (outcome == _RefreshOutcome.sessionDead) {
        // refresh_token พังจริง -> แจ้งชั้นบนให้ล้าง storage + ยืนยันตัวตนใหม่
        _notifier.notifySessionExpired(SessionExpiredReason.invalid);
      }
      // transientFailure -> ปล่อย 401 เดิมไปให้ปลายทางจัดการ ไม่บังคับ re-verify
    }

    handler.next(err);
  }

  Future<_RefreshOutcome> _ensureRefreshed() {
    if (_pendingRefresh != null) return _pendingRefresh!;
    final future = _doRefresh();
    _pendingRefresh = future;
    future.whenComplete(() => _pendingRefresh = null);
    return future;
  }

  Future<_RefreshOutcome> _doRefresh() async {
    // ใช้ getIt<T>() แบบ lazy ไม่ใช่ constructor injection กัน circular dependency
    final tokenStorage = getIt<SecureTokenStorage>();
    final authService = getIt<AuthService>();

    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return _RefreshOutcome
          .sessionDead; // ไม่มี refresh_token เลย ถือว่า session ตายจริง
    }

    try {
      final result = await authService.refresh(refreshToken);
      _session.setAccessToken(result.accessToken);
      return _RefreshOutcome.success;
    } on RefreshTokenRevokedException {
      return _RefreshOutcome.sessionDead;
    } on RefreshTokenExpiredException {
      return _RefreshOutcome.sessionDead;
    } on RefreshTokenInvalidException {
      return _RefreshOutcome.sessionDead;
    } on AppException {
      // NetworkException ฯลฯ -> ต่อ backend ไม่ได้ชั่วคราว ไม่ใช่ session พังจริง
      return _RefreshOutcome.transientFailure;
    }
  }
}
