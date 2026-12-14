import 'package:ameenx/data/models/welfare_promotion_models.dart';

abstract class WelfarePromotionRepository {
  Future<List<WelfarePromotionItem>> getPromotions();
}
