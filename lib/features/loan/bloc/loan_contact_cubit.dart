import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/loan/bloc/loan_contact_state.dart';
import 'package:ameenx/features/loan/domain/repo/loan_contact_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class LoanContactCubit extends Cubit<LoanContactState> {
  final LoanContactRepository _repository;

  LoanContactCubit(this._repository) : super(const LoanContactInitial());

  Future<void> load() async {
    emit(const LoanContactLoading());
    try {
      final loans = await _repository.getMyLoans();
      emit(LoanContactLoaded(loans));
    } on StepUpTokenInvalidException catch (e) {
      emit(LoanContactFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(LoanContactFailure(e.message));
    } catch (_) {
      emit(const LoanContactFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
