import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'forgot_pin_member_id_event.dart';
part 'forgot_pin_member_id_state.dart';

@injectable
class ForgotPinMemberIdBloc
    extends Bloc<ForgotPinMemberIdEvent, ForgotPinMemberIdState> {
  static const int maxAttempts = 3;

  final AuthRepository _authRepository;
  int _attemptCount = 0;

  ForgotPinMemberIdBloc(this._authRepository)
    : super(const ForgotPinMemberIdInitial()) {
    on<ForgotPinMemberIdSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    ForgotPinMemberIdSubmitted event,
    Emitter<ForgotPinMemberIdState> emit,
  ) async {
    emit(const ForgotPinMemberIdLoading());
    try {
      await _authRepository.forgotPinVerifyMemberId(event.memId);
      emit(const ForgotPinMemberIdSuccess());
    } on StateError {
      emit(
        const ForgotPinMemberIdFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on RateLimitedException catch (e) {
      // ⚠️ ต้องดักก่อน AppException เพราะเป็น subclass — และ "ห้าม" นับเป็นการกรอกผิด
      // ผู้ใช้แค่ยิงถี่เกินไป ยังไม่ได้กรอกอะไรผิดเลย
      emit(ForgotPinMemberIdFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(ForgotPinMemberIdFailure(e.message, mustRestartFlow: mustRestart));
    } catch (_) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(
        ForgotPinMemberIdFailure(
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
          mustRestartFlow: mustRestart,
        ),
      );
    }
  }
}
