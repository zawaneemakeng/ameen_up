import 'package:ameenx/data/models/loan_detail_models.dart';
import 'package:ameenx/data/services/loan_detail_service.dart';
import 'package:ameenx/features/loan/domain/repo/loan_detail_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LoanDetailRepository)
class LoanDetailRepositoryImpl implements LoanDetailRepository {
  final LoanDetailService _service;

  LoanDetailRepositoryImpl(this._service);

  @override
  Future<LoanDetailItem> getLoanDetail({required String lcontId}) =>
      _service.getLoanDetail(lcontId: lcontId);
}
