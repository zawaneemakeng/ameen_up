import 'package:ameenx/data/models/saving_account_models.dart';

abstract class SavingAccountRepository {
  /// รายการบัญชีเงินฝากทั้งหมดของสมาชิก — ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้ายังไม่ผ่าน
  Future<List<SavingAccountItem>> getMyAccounts();
}
