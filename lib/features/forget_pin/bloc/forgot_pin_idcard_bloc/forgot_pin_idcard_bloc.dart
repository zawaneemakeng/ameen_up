import 'package:ameenx/core/env/api_environment.dart';
import 'package:ameenx/core/env/env.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'forgot_pin_idcard_event.dart';
part 'forgot_pin_idcard_state.dart';

@injectable
class ForgotPinIdCardBloc
    extends Bloc<ForgotPinIdCardEvent, ForgotPinIdCardState> {
  final AuthRepository _authRepository;

  ForgotPinIdCardBloc(this._authRepository)
    : super(const ForgotPinIdCardInitial()) {
    on<ForgotPinIdCardSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    ForgotPinIdCardSubmitted event,
    Emitter<ForgotPinIdCardState> emit,
  ) async {
    emit(const ForgotPinIdCardLoading());
    try {
      // เหมือน flow สมัคร — บัญชีทดสอบต้องยิงเข้า staging ทั้ง flow
      await setUseStagingApi(Env.isDemoIdCard(event.idCard));

      await _authRepository.forgotPinVerifyIdCard(event.idCard);
      emit(const ForgotPinIdCardSuccess());
    } on RateLimitedException catch (e) {
      // ต้องดักก่อน AppException เพราะเป็น subclass — ให้หน้าจอนับถอยหลังแทน
      emit(ForgotPinIdCardFailure(e.message, retryAfter: e.retryAfter));
    } on AppException catch (e) {
      emit(ForgotPinIdCardFailure(e.message));
    } catch (_) {
      emit(const ForgotPinIdCardFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
