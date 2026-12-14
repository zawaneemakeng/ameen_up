import 'package:ameenx/data/models/welfare_models.dart';

abstract class WelfareRepository {
  /// ประวัติการใช้สวัสดิการ กรองตาม "ปี" — ต้องผ่าน step-up มาก่อน
  Future<WelfareHistoryListResponse> getHistory({required int year});
}
