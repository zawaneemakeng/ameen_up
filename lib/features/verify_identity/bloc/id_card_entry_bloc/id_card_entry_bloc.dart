import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'id_card_entry_event.dart';
part 'id_card_entry_state.dart';

@injectable
class IdCardEntryBloc extends Bloc<IdCardEntryEvent, IdCardEntryState> {
  final AuthRepository _authRepository;

  IdCardEntryBloc(this._authRepository) : super(const IdCardEntryInitial()) {
    on<IdCardSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    IdCardSubmitted event,
    Emitter<IdCardEntryState> emit,
  ) async {
    emit(const IdCardEntryLoading());
    try {
      // เลขบัตรทดสอบ = ย้ายไปคุยกับ staging ทั้ง flow, เลขบัตรจริง = กลับ production
      // (ต้องมาก่อน verifyIdCard เพราะมันต่อ chain token จากเครื่องปลายทาง)
      await _authRepository.prepareApiEnvironmentForIdCard(event.idCard);

      await _authRepository.verifyIdCard(event.idCard);
      emit(const IdCardEntrySuccess());
    } on ChainTokenInvalidException catch (e) {
      emit(IdCardEntryFailure(e.message, mustRestartFlow: true));
    } on RateLimitedException catch (e) {
      // ต้องดักก่อน AppException เพราะเป็น subclass — ให้หน้าจอนับถอยหลังแทน
      emit(IdCardEntryFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      // ครอบ AppException อื่นๆ ทั้งหมด — โชว์ e.message จริงแทนข้อความ generic
      emit(IdCardEntryFailure(e.message));
    } catch (_) {
      // กันไว้เผื่อ error ที่ไม่ใช่ AppException
      emit(const IdCardEntryFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
