import 'package:ameenx/data/models/overview_models.dart';

abstract class OverviewRepository {
  /// ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้ายังไม่ผ่าน
  Future<OverviewData> getOverview();
}
