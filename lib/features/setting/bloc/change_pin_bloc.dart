import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/session_expired_notifier.dart';

// ---------------- Events ----------------
sealed class ChangePinEvent extends Equatable {
  const ChangePinEvent();
  @override
  List<Object?> get props => [];
}

class ChangePinSubmitted extends ChangePinEvent {
  final String oldPin;
  final String newPin;
  const ChangePinSubmitted({required this.oldPin, required this.newPin});

  @override
  List<Object?> get props => [oldPin, newPin];
}

// ---------------- States ----------------
sealed class ChangePinState extends Equatable {
  const ChangePinState();
  @override
  List<Object?> get props => [];
}

class ChangePinInitial extends ChangePinState {
  const ChangePinInitial();
}

class ChangePinLoading extends ChangePinState {
  const ChangePinLoading();
}

class ChangePinSuccess extends ChangePinState {
  const ChangePinSuccess();
}

class ChangePinFailure extends ChangePinState {
  final String message;

  /// true เมื่อ PIN เดิมผิด -> เคลียร์แค่ช่อง "PIN เดิม" ให้กรอกใหม่ ไม่เคลียร์ช่อง PIN ใหม่ที่กรอกไว้
  final bool isInvalidOldPin;

  /// true เมื่อ session พังจริง (token ใช้ไม่ได้ หรือ PIN ผิดครบ 5 ครั้งจนล็อก) -> ต้องเด้งไป verify-identity ใหม่
  final bool mustReauthenticate;

  /// สาเหตุที่ต้อง reauthenticate (ใช้ตอน mustReauthenticate == true)
  final SessionExpiredReason reauthenticateReason;

  const ChangePinFailure(
    this.message, {
    this.isInvalidOldPin = false,
    this.mustReauthenticate = false,
    this.reauthenticateReason = SessionExpiredReason.invalid,
  });

  @override
  List<Object?> get props => [
    message,
    isInvalidOldPin,
    mustReauthenticate,
    reauthenticateReason,
  ];
}

// ---------------- Bloc ----------------
@injectable
class ChangePinBloc extends Bloc<ChangePinEvent, ChangePinState> {
  final AuthRepository _authRepository;

  ChangePinBloc(this._authRepository) : super(const ChangePinInitial()) {
    on<ChangePinSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    ChangePinSubmitted event,
    Emitter<ChangePinState> emit,
  ) async {
    emit(const ChangePinLoading());
    try {
      await _authRepository.changePin(
        oldPin: event.oldPin,
        newPin: event.newPin,
      );
      emit(const ChangePinSuccess());
    } on InvalidCurrentPinException catch (e) {
      emit(ChangePinFailure(e.message, isInvalidOldPin: true));
    } on PinLockedException catch (e) {
      emit(
        ChangePinFailure(
          e.message,
          mustReauthenticate: true,
          reauthenticateReason: SessionExpiredReason.pinLocked,
        ),
      );
    } on SamePinException catch (e) {
      emit(ChangePinFailure(e.message));
    } on PinPolicyException catch (e) {
      emit(ChangePinFailure(e.message));
    } on AccessTokenInvalidException catch (e) {
      emit(ChangePinFailure(e.message, mustReauthenticate: true));
    } on AppException catch (e) {
      emit(ChangePinFailure(e.message));
    } catch (_) {
      emit(const ChangePinFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
