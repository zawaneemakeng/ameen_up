import 'package:ameenx/data/models/recent_activity_models.dart';

abstract class RecentActivityRepository {
  /// รายการล่าสุด รวม 3 หมวด (บัญชี/สินเชื่อ/หุ้น) — ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้ายังไม่ผ่าน
  /// [year] = null -> ไม่กรองปี, ระบุมา -> กรองเฉพาะรายการในปีนั้น
  Future<List<RecentActivityItem>> getRecentActivity({
    int? year,
    int limit = 12,
    int offset = 0,
  });
}
