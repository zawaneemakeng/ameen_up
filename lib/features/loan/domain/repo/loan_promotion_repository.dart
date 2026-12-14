import 'package:ameenx/data/models/loan_promotion_models.dart';

abstract class LoanPromotionRepository {
  /// รายการ "แนะนำสินเชื่อ" ที่เปิดให้ยื่นกู้อยู่ตอนนี้ เป็น public ไม่ต้อง step-up
  Future<List<LoanPromotionItem>> getPromotions();
}
