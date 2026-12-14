import 'package:ameenx/data/models/saving_account_models.dart';
import 'package:ameenx/data/services/saving_account_service.dart';
import 'package:ameenx/features/accounts/domain/repo/saving_account_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SavingAccountRepository)
class SavingAccountRepositoryImpl implements SavingAccountRepository {
  final SavingAccountService _service;

  SavingAccountRepositoryImpl(this._service);

  @override
  Future<List<SavingAccountItem>> getMyAccounts() => _service.getMyAccounts();
}
