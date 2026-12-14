import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/features/accounts/domain/repo/saving_account_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'saving_account_state.dart';

@injectable
class SavingAccountCubit extends Cubit<SavingAccountState> {
  final SavingAccountRepository _repository;

  SavingAccountCubit(this._repository) : super(const SavingAccountInitial());

  Future<void> load() async {
    emit(const SavingAccountLoading());
    try {
      final accounts = await _repository.getMyAccounts();
      emit(SavingAccountLoaded(accounts));
    } on StepUpTokenInvalidException catch (e) {
      emit(SavingAccountFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(SavingAccountFailure(e.message));
    } catch (_) {
      emit(const SavingAccountFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
