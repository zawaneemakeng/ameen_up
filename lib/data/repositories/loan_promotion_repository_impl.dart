import 'package:ameenx/data/models/loan_promotion_models.dart';
import 'package:ameenx/data/services/loan_promotion_service.dart';
import 'package:ameenx/features/loan/domain/repo/loan_promotion_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LoanPromotionRepository)
class LoanPromotionRepositoryImpl implements LoanPromotionRepository {
  final LoanPromotionService _service;

  LoanPromotionRepositoryImpl(this._service);

  @override
  Future<List<LoanPromotionItem>> getPromotions() => _service.getPromotions();
}
