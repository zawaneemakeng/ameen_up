import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/nobook_transaction_models.dart';
import 'package:ameenx/features/accounts/domain/repo/nobook_transaction_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'nobook_transaction_state.dart';

@injectable
class AccountTransactionCubit extends Cubit<AccountTransactionState> {
  final AccountTransactionRepository _repository;

  AccountTransactionCubit(this._repository)
    : super(const AccountTransactionInitial());

  Future<void> load({required String accountNo, int? year, int? month}) async {
    final now = DateTime.now();
    final targetYear = year ?? now.year;
    final targetMonth = month ?? now.month;

    emit(AccountTransactionLoading(targetYear, targetMonth));
    try {
      final result = await _repository.getHistory(
        accountNo: accountNo,
        year: targetYear,
        month: targetMonth,
      );
      emit(
        AccountTransactionLoaded(
          year: result.year,
          month: result.month,
          items: result.items.where(_hasAmount).toList(),
        ),
      );
    } on StepUpTokenInvalidException catch (e) {
      emit(
        AccountTransactionFailure(
          targetYear,
          targetMonth,
          e.message,
          needsStepUp: true,
        ),
      );
    } on AppException catch (e) {
      emit(AccountTransactionFailure(targetYear, targetMonth, e.message));
    } catch (_) {
      emit(
        AccountTransactionFailure(
          targetYear,
          targetMonth,
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
        ),
      );
    }
  }

  static bool _hasAmount(AccountTransactionItem item) =>
      item.amount.abs() >= 0.005;
}
