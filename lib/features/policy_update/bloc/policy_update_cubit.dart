import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/terms_of_service_models.dart';
import 'package:ameenx/features/policy_update/domain/repo/policy_update_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'policy_update_state.dart';

@injectable
class PolicyUpdateCubit extends Cubit<PolicyUpdateState> {
  final PolicyUpdateRepository _repository;

  PolicyUpdateCubit(this._repository) : super(const PolicyUpdateLoading());

  Future<void> load() async {
    emit(const PolicyUpdateLoading());
    try {
      final status = await _repository.getStatus();
      // ทันสมัยอยู่แล้ว (เช่นกดยอมรับจากอีกเครื่องไปก่อนหน้านี้) -> ผ่านไปเลย
      if (status.upToDate) {
        emit(const PolicyUpdateAccepted());
        return;
      }
      emit(PolicyUpdateLoaded(status));
    } on AccessTokenInvalidException catch (e) {
      emit(PolicyUpdateFailure(e.message, needsReauth: true));
    } on AppException catch (e) {
      emit(PolicyUpdateFailure(e.message));
    } catch (_) {
      emit(const PolicyUpdateFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  Future<void> accept() async {
    final current = state;
    if (current is! PolicyUpdateLoaded) return;

    emit(PolicyUpdateAccepting(current.status));
    try {
      await _repository.accept(current.status.currentVersion);
      emit(const PolicyUpdateAccepted());
    } on PolicyVersionMismatchException {
      // version ใหม่ทับระหว่างที่กำลังอ่านอยู่พอดี — โหลดฉบับล่าสุดมาให้อ่าน/ยอมรับใหม่
      await load();
    } on AccessTokenInvalidException catch (e) {
      emit(PolicyUpdateFailure(e.message, needsReauth: true));
    } on AppException catch (e) {
      emit(PolicyUpdateFailure(e.message));
    } catch (_) {
      emit(const PolicyUpdateFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
