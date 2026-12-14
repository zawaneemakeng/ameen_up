import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'member_id_entry_event.dart';
part 'member_id_entry_state.dart';

@injectable
class MemberIdEntryBloc extends Bloc<MemberIdEntryEvent, MemberIdEntryState> {
  static const int maxAttempts = 3;

  final AuthRepository _authRepository;
  int _attemptCount = 0;

  MemberIdEntryBloc(this._authRepository)
    : super(const MemberIdEntryInitial()) {
    on<MemberIdSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    MemberIdSubmitted event,
    Emitter<MemberIdEntryState> emit,
  ) async {
    emit(const MemberIdEntryLoading());
    try {
      await _authRepository.verifyMemberId(event.memId);
      emit(const MemberIdEntrySuccess());
    } on StateError {
      // เรียกข้าม step มา (ไม่มี token จาก step 1) -> บังคับกลับ step 1 ทันที ไม่นับ attempt
      emit(
        const MemberIdEntryFailure(
          'กรุณาเริ่มต้นใหม่อีกครั้ง',
          mustRestartFlow: true,
        ),
      );
    } on RateLimitedException catch (e) {
      // ⚠️ ต้องดักก่อน AppException เพราะเป็น subclass — และ "ห้าม" นับเป็นการกรอกผิด
      // ผู้ใช้แค่ยิงถี่เกินไป ยังไม่ได้กรอกอะไรผิดเลย
      emit(MemberIdEntryFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(MemberIdEntryFailure(e.message, mustRestartFlow: mustRestart));
    } catch (_) {
      _attemptCount++;
      final mustRestart = _attemptCount >= maxAttempts;
      emit(
        MemberIdEntryFailure(
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
          mustRestartFlow: mustRestart,
        ),
      );
    }
  }
}
