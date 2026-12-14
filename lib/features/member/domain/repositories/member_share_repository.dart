import 'package:ameenx/data/models/member_share_models.dart';

abstract class MemberShareRepository {
  /// ข้อมูลหุ้นทั้งหมดของสมาชิก — โยน StepUpTokenInvalidException ถ้ายังไม่ได้ step-up หรือหมดอายุ
  Future<MemberShareListResponse> getMyShares();
}
