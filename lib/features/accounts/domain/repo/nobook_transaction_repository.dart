import 'package:ameenx/data/models/nobook_transaction_models.dart';

abstract class AccountTransactionRepository {
  /// ประวัติเคลื่อนไหวของบัญชี กรองเฉพาะเดือน — ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้ายังไม่ผ่าน
  Future<AccountHistoryListResponse> getHistory({
    required String accountNo,
    required int year,
    required int month,
  });

  /// รายการเดินบัญชีตามช่วงเดือน (สูงสุด 12 เดือน) สำหรับหน้า "ขอ Statement"
  Future<AccountStatementData> getStatement(AccountStatementRequest request);

  /// statement ชุดเดียวกันในรูปแบบ PDF ที่ backend สร้างให้
  Future<StatementPdfData> getStatementPdf(AccountStatementRequest request);
}
