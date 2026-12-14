import 'package:ameenx/data/models/nobook_transaction_models.dart';
import 'package:ameenx/data/services/nobook_transaction_service.dart';
import 'package:ameenx/features/accounts/domain/repo/nobook_transaction_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: AccountTransactionRepository)
class AccountTransactionRepositoryImpl implements AccountTransactionRepository {
  final AccountTransactionService _service;

  AccountTransactionRepositoryImpl(this._service);

  @override
  Future<AccountHistoryListResponse> getHistory({
    required String accountNo,
    required int year,
    required int month,
  }) => _service.getHistory(accountNo: accountNo, year: year, month: month);

  @override
  Future<AccountStatementData> getStatement(AccountStatementRequest request) =>
      _service.getStatement(request);

  @override
  Future<StatementPdfData> getStatementPdf(AccountStatementRequest request) =>
      _service.getStatementPdf(request);
}
