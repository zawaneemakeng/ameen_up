import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/data/services/loan_payment_service.dart';
import 'package:ameenx/features/loan/domain/repo/loan_payment_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LoanPaymentRepository)
class LoanPaymentRepositoryImpl implements LoanPaymentRepository {
  final LoanPaymentService _service;

  LoanPaymentRepositoryImpl(this._service);

  @override
  Future<LoanHistoryListResponse> getHistory({
    required String lcontId,
    required int year,
  }) => _service.getHistory(lcontId: lcontId, year: year);
}
