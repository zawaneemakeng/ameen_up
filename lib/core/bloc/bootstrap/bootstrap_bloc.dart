import 'package:ameenx/core/network/connection_error_kind.dart';
import 'dart:async';

import 'package:ameenx/core/enum/session_status.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../features/verify_identity/domain/repositories/auth_repository.dart';
import '../../notifications/push_notification_service.dart';

// ---------------- Events ----------------
sealed class BootstrapEvent extends Equatable {
  const BootstrapEvent();
  @override
  List<Object?> get props => [];
}

class BootstrapStarted extends BootstrapEvent {
  const BootstrapStarted();
}

// ---------------- States ----------------
sealed class BootstrapState extends Equatable {
  const BootstrapState();
  @override
  List<Object?> get props => [];
}

class BootstrapInitial extends BootstrapState {
  const BootstrapInitial();
}

class BootstrapLoading extends BootstrapState {
  const BootstrapLoading();
}

/// คุยกับ server ไม่สำเร็จ — ต่างจาก Unauthenticated ตรงที่ไม่รู้ว่า session ยัง valid ไหม เลยไม่ควร clear session ทันที
///
/// [kind] มีไว้เลือกข้อความบอกผู้ใช้เท่านั้น (เน็ต/ปิดปรับปรุง/ระบบขัดข้อง)
class BootstrapNetworkError extends BootstrapState {
  final ConnectionErrorKind kind;
  const BootstrapNetworkError(this.kind);

  @override
  List<Object?> get props => [kind];
}

/// มี refresh_token ที่ valid -> เข้า home ได้เลย
class BootstrapAuthenticated extends BootstrapState {
  const BootstrapAuthenticated();
}

/// ไม่มี session เลย หรือถูก revoke/expired -> ไปหน้า Welcome แบบเดียวกับแอปที่ติดตั้งใหม่
///
/// ⚠️ ไม่บอกผู้ใช้ว่า "ถูกใช้งานจากอุปกรณ์อื่น" — backend ตอบ revoked ได้หลายสาเหตุ
/// (ยืนยันตัวตนใหม่, PIN ผิดครบ 5 ครั้ง, logout) ผู้ใช้ที่ไม่ได้เข้าเครื่องอื่นเห็นแล้วตกใจ
class BootstrapUnauthenticated extends BootstrapState {
  const BootstrapUnauthenticated();

  @override
  List<Object?> get props => [];
}

// ---------------- Bloc ----------------
@injectable
class BootstrapBloc extends Bloc<BootstrapEvent, BootstrapState> {
  final AuthRepository _authRepository;
  final PushNotificationService _pushNotificationService;

  BootstrapBloc(this._authRepository, this._pushNotificationService)
    : super(const BootstrapInitial()) {
    on<BootstrapStarted>(_onStarted);
  }

  Future<void> _onStarted(
    BootstrapStarted event,
    Emitter<BootstrapState> emit,
  ) async {
    emit(const BootstrapLoading());

    final status = await _authRepository.bootstrapSession();

    switch (status) {
      case SessionStatus.valid:
        // ไม่ await ตรงๆ กันไม่ให้ยิง push token ช้า/พลาด ไปหน่วง navigate เข้าแอปหลัก
        unawaited(_pushNotificationService.registerCurrentToken());
        emit(const BootstrapAuthenticated());
      case SessionStatus.noSession:
      case SessionStatus.revokedOrExpired:
        emit(const BootstrapUnauthenticated());
      case SessionStatus.networkError:
        // ต่อไม่ติดตั้งแต่แรก — ต้องถาม OS ก่อนว่าเน็ตเครื่องหลุดจริง หรือ server ดับ
        // (เดิมเหมาเป็น offline ทุกเคส ปิด server แล้วขึ้น "เชื่อมต่ออินเทอร์เน็ตไม่ได้")
        emit(BootstrapNetworkError(await resolveConnectionErrorKind()));
      case SessionStatus.maintenance:
        emit(const BootstrapNetworkError(ConnectionErrorKind.maintenance));
      case SessionStatus.serverError:
        emit(const BootstrapNetworkError(ConnectionErrorKind.serverError));
    }
  }
}
