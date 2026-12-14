import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'forgot_pin_otp_event.dart';
part 'forgot_pin_otp_state.dart';

/// step D+E ของ flow ลืม PIN — โครงเดียวกับ OtpEntryBloc ของ flow สมัครใหม่
/// ต่างกันแค่ยิงคนละ endpoint และจบด้วย provisionToken อย่างเดียว (ไม่มี isNewUser)
@injectable
class ForgotPinOtpBloc extends Bloc<ForgotPinOtpEvent, ForgotPinOtpState> {
  static const int maxAttempts = 3;

  final AuthRepository _authRepository;
  int _attemptCount = 0;

  ForgotPinOtpBloc(this._authRepository) : super(const ForgotPinOtpInitial()) {
    on<ForgotPinOtpRequested>(_onRequested);
    on<ForgotPinOtpSubmitted>(_onSubmitted);
  }

  /// ยิงทั้งตอนเข้าหน้าครั้งแรก และตอนกด "ส่งรหัสใหม่" หลังนาฬิกาหมดเวลา
  Future<void> _onRequested(
    ForgotPinOtpRequested event,
    Emitter<ForgotPinOtpState> emit,
  ) async {
    emit(const ForgotPinOtpSending());
    try {
      final result = await _authRepository.forgotPinRequestOtp();
      _attemptCount = 0; // ขอรหัสใหม่ = เริ่มนับ attempt ใหม่
      emit(
        ForgotPinOtpReady(
          phoneMasked: result.phoneMasked,
          expiresIn: result.expiresIn,
        ),
      );
    } on StateError {
      emit(
        const ForgotPinOtpFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on ChainTokenInvalidException catch (e) {
      emit(ForgotPinOtpFailure(e.message, mustRestartFlow: true));
    } on PhoneNotRegisteredException catch (e) {
      // ไม่มีเบอร์ในระบบ -> กดส่งใหม่กี่ครั้งก็ไม่ได้ ต้องให้ไปติดต่อเจ้าหน้าที่
      emit(ForgotPinOtpFailure(e.message, mustRestartFlow: true));
    } on RateLimitedException catch (e) {
      // ขอ OTP ถี่เกิน limit (RATE_LIMIT_REQUEST_OTP) — ต้องกันไม่ให้กดส่งใหม่ทันที
      emit(ForgotPinOtpSendFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      // ส่งไม่สำเร็จไม่นับเป็นการกรอกผิด — ให้กดส่งใหม่ได้เลย
      emit(ForgotPinOtpSendFailure(e.message));
    } catch (_) {
      emit(ForgotPinOtpSendFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  Future<void> _onSubmitted(
    ForgotPinOtpSubmitted event,
    Emitter<ForgotPinOtpState> emit,
  ) async {
    emit(const ForgotPinOtpLoading());
    try {
      final provisionToken = await _authRepository.forgotPinVerifyOtp(
        event.otp,
      );
      emit(ForgotPinOtpSuccess(provisionToken));
    } on StateError {
      emit(
        const ForgotPinOtpFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on OtpExpiredException catch (e) {
      // หมดอายุ/ถูกใช้แล้ว — กรอกซ้ำไม่ช่วย ต้องกดขอรหัสใหม่ ไม่นับเป็น attempt
      emit(ForgotPinOtpExpired(e.message));
    } on RateLimitedException catch (e) {
      // ⚠️ ต้องดักก่อน AppException เพราะเป็น subclass — และ "ห้าม" นับเป็นการกรอกผิด
      // ผู้ใช้แค่ยิงถี่เกินไป ยังไม่ได้กรอกอะไรผิดเลย
      emit(ForgotPinOtpFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(ForgotPinOtpFailure(e.message, mustRestartFlow: mustRestart));
    } catch (_) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(
        ForgotPinOtpFailure(
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
          mustRestartFlow: mustRestart,
        ),
      );
    }
  }
}
