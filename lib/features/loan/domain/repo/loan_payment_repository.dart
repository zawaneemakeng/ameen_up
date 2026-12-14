import 'package:ameenx/data/models/loan_payment_models.dart';

abstract class LoanPaymentRepository {
  /// ประวัติการชำระของสัญญาที่ระบุ กรองตามปี ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้าไม่ผ่าน
  Future<LoanHistoryListResponse> getHistory({
    required String lcontId,
    required int year,
  });
}
