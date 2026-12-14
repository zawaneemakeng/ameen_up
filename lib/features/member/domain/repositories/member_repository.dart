import 'package:ameenx/data/models/member_models.dart';

abstract class MemberRepository {
  /// ข้อมูลพื้นฐาน (access_token พอ) โยน AppException ถ้า error
  Future<MemberBasicResponse> getBasic();

  /// ข้อมูลอ่อนไหว ต้องผ่าน step-up มาก่อน โยน StepUpTokenInvalidException ถ้าไม่ผ่าน
  Future<MemberDetailResponse> getDetail();
}
