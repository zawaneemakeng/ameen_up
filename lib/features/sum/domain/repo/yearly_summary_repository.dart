import 'package:ameenx/data/models/yearly_summary_models.dart';

abstract class YearlySummaryRepository {
  /// สถิติรวมค่าใช้จ่าย/รายรับของเดือนที่ระบุ — ต้องผ่าน step-up มาก่อน
  Future<YearlySummaryResponse> getSummary({
    required int year,
    required int month,
  });
}
