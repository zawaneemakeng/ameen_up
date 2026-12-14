import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/loan_detail_models.dart';
import 'package:ameenx/features/loan/domain/repo/loan_detail_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'loan_detail_state.dart';

/// ไม่เก็บ lcontId ไว้ใน state ผู้เรียกส่งเข้ามาทุกครั้งที่ load() แทน
@injectable
class LoanDetailCubit extends Cubit<LoanDetailState> {
  final LoanDetailRepository _repository;

  LoanDetailCubit(this._repository) : super(const LoanDetailInitial());

  Future<void> load({required String lcontId}) async {
    emit(const LoanDetailLoading());
    try {
      final item = await _repository.getLoanDetail(lcontId: lcontId);
      emit(LoanDetailLoaded(item));
    } on StepUpTokenInvalidException catch (e) {
      emit(LoanDetailFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(LoanDetailFailure(e.message));
    } catch (_) {
      emit(const LoanDetailFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
