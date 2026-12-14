import 'package:ameenx/data/models/taawun_promotion_models.dart';
import 'package:ameenx/data/services/taawun_promotion_service.dart';
import 'package:ameenx/features/taawun/domain/repo/taawun_promotion_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TaawunPromotionRepository)
class TaawunPromotionRepositoryImpl implements TaawunPromotionRepository {
  final TaawunPromotionService _service;

  TaawunPromotionRepositoryImpl(this._service);

  @override
  Future<List<TaawunPromotionItem>> getPromotions() => _service.getPromotions();
}
