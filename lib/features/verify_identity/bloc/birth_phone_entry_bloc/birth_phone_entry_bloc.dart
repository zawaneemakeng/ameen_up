import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'birth_phone_entry_event.dart';
part 'birth_phone_entry_state.dart';

@injectable
class BirthPhoneEntryBloc
    extends Bloc<BirthPhoneEntryEvent, BirthPhoneEntryState> {
  static const int maxAttempts = 3;

  /// ⚠️ ห้ามบอกว่าผิดช่องไหน (วันเกิด/เบอร์โทร) — ตั้งใจให้ผู้ใช้เดาไม่ได้ว่าข้อมูล
  /// ส่วนไหนของสมาชิกที่ตรงอยู่แล้ว ยกเว้นเคสเบอร์โทรไม่ตรง/ไม่มีในระบบที่ต้องบอก
  /// ตรงๆ เพราะกรอกใหม่เองไม่ช่วย ต้องให้สหกรณ์อัปเดตเบอร์ให้
  static const String invalidDataMessage =
      'ข้อมูลไม่ถูกต้อง กรุณาตรวจสอบอีกครั้ง';

  final AuthRepository _authRepository;
  int _attemptCount = 0;

  BirthPhoneEntryBloc(this._authRepository)
    : super(const BirthPhoneEntryInitial()) {
    on<BirthPhoneSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    BirthPhoneSubmitted event,
    Emitter<BirthPhoneEntryState> emit,
  ) async {
    emit(const BirthPhoneEntryLoading());
    try {
      final skipIdCardPhoto = await _authRepository.verifyBirthPhone(
        birthDate: event.birthDate,
        mobileTel: event.mobileTel,
      );
      emit(BirthPhoneEntrySuccess(skipIdCardPhoto: skipIdCardPhoto));
    } on StateError {
      emit(
        const BirthPhoneEntryFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on PhoneNotRegisteredException catch (e) {
      // ✅ ไม่นับ attempt เลย เพราะไม่ใช่ความผิดของ user ที่กรอกผิด
      emit(BirthPhoneEntryFailure(e.message, contactStaffRequired: true));
    } on BirthDateMismatchException {
      // นับเป็นการกรอกผิด 1 ครั้งเหมือน error อื่น — แต่กลืน e.message
      // ('วันเกิดไม่ถูกต้อง') ทิ้ง ใช้ข้อความกลางๆ แทน ไม่ชี้ว่าผิดช่องไหน
      _attemptCount++;
      emit(
        BirthPhoneEntryFailure(
          invalidDataMessage,
          mustRestartFlow: _attemptCount >= maxAttempts,
        ),
      );
    } on PhoneMismatchException catch (e) {
      // ✅ ไม่นับ attempt เหมือน PhoneNotRegisteredException — เบอร์ในระบบผิด/เก่า
      // กรอกใหม่กี่ครั้งก็ไม่ผ่าน ต้องให้สหกรณ์แก้ข้อมูลให้เท่านั้น (bottom sheet
      // เดียวกัน ไม่ใช่ error ใต้ช่องกรอกแบบเดิมที่ให้ผู้ใช้ลองใหม่เอง)
      emit(BirthPhoneEntryFailure(e.message, contactStaffRequired: true));
    } on RateLimitedException catch (e) {
      // ⚠️ ต้องดักก่อน AppException เพราะเป็น subclass — และ "ห้าม" นับเป็นการกรอกผิด
      // ผู้ใช้แค่ยิงถี่เกินไป ยังไม่ได้กรอกอะไรผิดเลย
      emit(BirthPhoneEntryFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(BirthPhoneEntryFailure(e.message, mustRestartFlow: mustRestart));
    } catch (_) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(
        BirthPhoneEntryFailure(
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
          mustRestartFlow: mustRestart,
        ),
      );
    }
  }
}
