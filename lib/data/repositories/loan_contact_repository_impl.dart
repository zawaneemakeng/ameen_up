import 'package:ameenx/data/models/loan_contact_models.dart';
import 'package:ameenx/data/services/loan_contact_service.dart';
import 'package:ameenx/features/loan/domain/repo/loan_contact_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LoanContactRepository)
class LoanContactRepositoryImpl implements LoanContactRepository {
  final LoanContactService _service;

  LoanContactRepositoryImpl(this._service);

  @override
  Future<List<LoanContactItem>> getMyLoans() => _service.getMyLoans();
}
