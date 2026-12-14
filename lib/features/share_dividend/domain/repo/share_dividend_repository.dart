import 'package:ameenx/data/models/share_dividend_models.dart';

abstract class ShareDividendRepository {
  /// [year] ไม่ระบุ -> ปีล่าสุด, ต้องผ่าน step-up มาก่อน
  Future<ShareDividendData> getDividend({int? year});

  /// ปันผลทุกปีในครั้งเดียว — ไม่มีข้อมูล = list ว่าง, ต้องผ่าน step-up มาก่อน
  Future<List<ShareDividendData>> getDividends();
}
