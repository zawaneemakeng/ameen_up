import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/notifications/push_notification_service.dart';
import '../../domain/repositories/auth_repository.dart';

// ---------------- Events ----------------
sealed class SetPinEvent extends Equatable {
  const SetPinEvent();
  @override
  List<Object?> get props => [];
}

class SetPinSubmitted extends SetPinEvent {
  final String pin;
  final String provisionToken;

  const SetPinSubmitted({required this.pin, required this.provisionToken});

  @override
  List<Object?> get props => [pin, provisionToken];
}

// ---------------- States ----------------
sealed class SetPinState extends Equatable {
  const SetPinState();
  @override
  List<Object?> get props => [];
}

class SetPinInitial extends SetPinState {
  const SetPinInitial();
}

class SetPinLoading extends SetPinState {
  const SetPinLoading();
}

/// ตั้ง PIN สำเร็จ = ได้ token คู่ใหม่แล้ว (เครื่องเก่าโดน revoke ไปแล้วฝั่ง backend)
class SetPinSuccess extends SetPinState {
  const SetPinSuccess();
}

class SetPinFailure extends SetPinState {
  final String message;

  /// true เมื่อ provision_token หมดอายุ -> ต้อง navigate กลับไป verify-identity
  final bool mustRestartFlow;

  const SetPinFailure(this.message, {this.mustRestartFlow = false});

  @override
  List<Object?> get props => [message, mustRestartFlow];
}

// ---------------- Bloc ----------------
@injectable
class SetPinBloc extends Bloc<SetPinEvent, SetPinState> {
  final AuthRepository _authRepository;
  final PushNotificationService _pushNotificationService;

  SetPinBloc(this._authRepository, this._pushNotificationService)
    : super(const SetPinInitial()) {
    on<SetPinSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    SetPinSubmitted event,
    Emitter<SetPinState> emit,
  ) async {
    emit(const SetPinLoading());
    try {
      await _authRepository.setPin(
        pin: event.pin,
        provisionToken: event.provisionToken,
      );
      // ลงทะเบียน push token ของเครื่องนี้ (ไม่ await กัน UI หน่วง)
      unawaited(_pushNotificationService.registerCurrentToken());
      emit(const SetPinSuccess());
    } on ProvisionTokenInvalidException catch (e) {
      emit(SetPinFailure(e.message, mustRestartFlow: true));
    } on PinPolicyException catch (e) {
      emit(SetPinFailure(e.message));
    } on AppException catch (e) {
      emit(SetPinFailure(e.message));
    } catch (_) {
      emit(const SetPinFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
