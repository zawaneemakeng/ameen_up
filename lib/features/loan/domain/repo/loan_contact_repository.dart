import 'package:ameenx/data/models/loan_contact_models.dart';

abstract class LoanContactRepository {
  /// รายการสัญญาสินเชื่อทั้งหมดของสมาชิก ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้าไม่ผ่าน
  Future<List<LoanContactItem>> getMyLoans();
}
