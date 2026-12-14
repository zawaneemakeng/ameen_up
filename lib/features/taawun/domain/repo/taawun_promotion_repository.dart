import 'package:ameenx/data/models/taawun_promotion_models.dart';

abstract class TaawunPromotionRepository {
  Future<List<TaawunPromotionItem>> getPromotions();
}
