import 'package:ameenx/data/models/loan_detail_models.dart';

abstract class LoanDetailRepository {
  /// รายละเอียดสัญญาสินเชื่อฉบับเดียว ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้าไม่ผ่าน
  Future<LoanDetailItem> getLoanDetail({required String lcontId});
}
