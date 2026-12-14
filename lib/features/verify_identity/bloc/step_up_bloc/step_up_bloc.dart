import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/session_expired_notifier.dart';
import '../../domain/repositories/auth_repository.dart';

// ---------------- Events ----------------
sealed class StepUpEvent extends Equatable {
  const StepUpEvent();
  @override
  List<Object?> get props => [];
}

class StepUpSubmitted extends StepUpEvent {
  final String pin;
  const StepUpSubmitted(this.pin);

  @override
  List<Object?> get props => [pin];
}

// ---------------- States ----------------
sealed class StepUpState extends Equatable {
  const StepUpState();
  @override
  List<Object?> get props => [];
}

class StepUpInitial extends StepUpState {
  const StepUpInitial();
}

class StepUpLoading extends StepUpState {
  const StepUpLoading();
}

class StepUpSuccess extends StepUpState {
  const StepUpSuccess();
}

class StepUpFailure extends StepUpState {
  final String message;

  /// true เมื่อ session พังจริง (ไม่ใช่แค่ PIN ผิด) -> ต้องเด้งไป verify-identity
  final bool mustReauthenticate;

  /// สาเหตุที่ต้อง reauthenticate (ใช้เมื่อ mustReauthenticate == true)
  final SessionExpiredReason reauthenticateReason;

  const StepUpFailure(
    this.message, {
    this.mustReauthenticate = false,
    this.reauthenticateReason = SessionExpiredReason.invalid,
  });

  @override
  List<Object?> get props => [
    message,
    mustReauthenticate,
    reauthenticateReason,
  ];
}

// ---------------- Bloc ----------------
@injectable
class StepUpBloc extends Bloc<StepUpEvent, StepUpState> {
  final AuthRepository _authRepository;

  StepUpBloc(this._authRepository) : super(const StepUpInitial()) {
    on<StepUpSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    StepUpSubmitted event,
    Emitter<StepUpState> emit,
  ) async {
    emit(const StepUpLoading());
    try {
      await _authRepository.stepUp(event.pin);
      emit(const StepUpSuccess());
    } on InvalidPinException catch (e) {
      emit(StepUpFailure(e.message));
    } on PinLockedException catch (e) {
      emit(
        StepUpFailure(
          e.message,
          mustReauthenticate: true,
          reauthenticateReason: SessionExpiredReason.pinLocked,
        ),
      );
    } on AccessTokenInvalidException catch (e) {
      emit(StepUpFailure(e.message, mustReauthenticate: true));
    } on AppException catch (e) {
      emit(StepUpFailure(e.message));
    } catch (_) {
      emit(const StepUpFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
