import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'otp_entry_event.dart';
part 'otp_entry_state.dart';

@injectable
class OtpEntryBloc extends Bloc<OtpEntryEvent, OtpEntryState> {
  static const int maxAttempts = 3;

  final AuthRepository _authRepository;
  int _attemptCount = 0;

  OtpEntryBloc(this._authRepository) : super(const OtpEntryInitial()) {
    on<OtpRequested>(_onRequested);
    on<OtpSubmitted>(_onSubmitted);
  }

  /// ยิงทั้งตอนเข้าหน้าครั้งแรก และตอนกด "ส่งรหัสใหม่" หลังนาฬิกาหมดเวลา
  Future<void> _onRequested(
    OtpRequested event,
    Emitter<OtpEntryState> emit,
  ) async {
    emit(const OtpEntrySending());
    try {
      final result = await _authRepository.requestOtp();
      // ขอรหัสใหม่ = เริ่มนับ attempt ใหม่ ไม่ให้ที่ผิดไปกับรหัสเก่ามาสะสมต่อ
      _attemptCount = 0;
      emit(
        OtpEntryReady(
          phoneMasked: result.phoneMasked,
          expiresIn: result.expiresIn,
        ),
      );
    } on StateError {
      // เรียกข้าม step มา (ไม่มี token จาก step 4) -> บังคับกลับ step 1 ทันที
      emit(
        const OtpEntryFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on ChainTokenInvalidException catch (e) {
      emit(OtpEntryFailure(e.message, mustRestartFlow: true));
    } on RateLimitedException catch (e) {
      // ขอ OTP ถี่เกิน limit (RATE_LIMIT_REQUEST_OTP) — ต้องกันไม่ให้กดส่งใหม่ทันที
      emit(OtpEntrySendFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      // ส่งไม่สำเร็จไม่นับเป็นการกรอกผิด — ให้กดส่งใหม่ได้เลย
      emit(OtpEntrySendFailure(e.message));
    } catch (_) {
      emit(OtpEntrySendFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  Future<void> _onSubmitted(
    OtpSubmitted event,
    Emitter<OtpEntryState> emit,
  ) async {
    emit(const OtpEntryLoading());
    try {
      final result = await _authRepository.verifyOtp(event.otp);
      emit(
        OtpEntrySuccess(
          provisionToken: result.provisionToken,
          isNewUser: result.isNewUser,
        ),
      );
    } on StateError {
      // เรียกข้าม step มา (ไม่มี token จาก step 4) -> บังคับกลับ step 1 ทันที ไม่นับ attempt
      emit(
        const OtpEntryFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on OtpExpiredException catch (e) {
      // หมดอายุ/ถูกใช้แล้ว — กรอกซ้ำไม่ช่วย ต้องกดขอรหัสใหม่ ไม่นับเป็น attempt
      emit(OtpEntryExpired(e.message));
    } on RateLimitedException catch (e) {
      // ⚠️ ต้องดักก่อน AppException เพราะเป็น subclass — และ "ห้าม" นับเป็นการกรอกผิด
      // ผู้ใช้แค่ยิงถี่เกินไป ยังไม่ได้กรอกอะไรผิดเลย
      emit(OtpEntryFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(OtpEntryFailure(e.message, mustRestartFlow: mustRestart));
    } catch (_) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(
        OtpEntryFailure(
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
          mustRestartFlow: mustRestart,
        ),
      );
    }
  }
}
