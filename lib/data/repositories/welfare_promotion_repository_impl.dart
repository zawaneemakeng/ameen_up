import 'package:ameenx/data/models/welfare_promotion_models.dart';
import 'package:ameenx/data/services/welfare_promotion_service.dart';
import 'package:ameenx/features/welfare/domain/repo/welfare_promotion_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: WelfarePromotionRepository)
class WelfarePromotionRepositoryImpl implements WelfarePromotionRepository {
  final WelfarePromotionService _service;

  WelfarePromotionRepositoryImpl(this._service);

  @override
  Future<List<WelfarePromotionItem>> getPromotions() =>
      _service.getPromotions();
}
