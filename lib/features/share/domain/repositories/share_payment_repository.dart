import 'package:ameenx/data/models/share_payment_models.dart';

abstract class SharePaymentRepository {
  /// ประวัติการชำระหุ้นตามปี (ค.ศ.) — ต้องผ่าน step-up มาก่อน
  Future<ShareHistoryListResponse> getHistory(int year);
}
