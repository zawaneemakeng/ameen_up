import 'package:ameenx/core/enum/session_status.dart';
import 'package:ameenx/data/models/terms_of_service_models.dart';

abstract class AuthRepository {
  // ---------------- flow ยืนยันตัวตน (step 1-5) ----------------

  /// เรียกก่อน [verifyIdCard] เสมอ — เลือกปลายทาง API ตามเลขบัตร (บัญชีทดสอบต้อง
  /// วิ่งเข้า staging ทั้ง flow) แล้วต่อ chain token ใหม่ถ้าเครื่องเปลี่ยน
  Future<void> prepareApiEnvironmentForIdCard(String idCard);

  Future<void> verifyIdCard(String idCard);
  Future<void> verifyMemberId(String memId);

  /// คืน true ถ้าข้าม step ถ่ายรูปบัตรได้เลย (บัญชี demo ของทีมตรวจแอป)
  Future<bool> verifyBirthPhone({
    required String birthDate,
    required String mobileTel,
  });
  Future<bool> verifyIdCardPhoto({
    required String ocrIdCard,
    required String imageBase64,
  }); // คืน matched ให้ UI ตัดสินใจว่าจะเตือนถ่ายใหม่ไหม
  /// step 5a: สั่งส่ง OTP — เรียกซ้ำได้ = ขอรหัสใหม่ คืนข้อมูลไว้โชว์/ตั้งนาฬิกาถอยหลัง
  Future<({String phoneMasked, int expiresIn})> requestOtp();

  Future<({String provisionToken, bool isNewUser})> verifyOtp(String otp);

  /// ตั้ง PIN ใหม่ด้วย provisionToken — สำเร็จแล้วจะ persist refresh_token อัตโนมัติ
  Future<void> setPin({required String pin, required String provisionToken});

  /// เรียกตอน bootstrap (splash) เพื่อเช็คว่ามี session ใช้ได้ไหม
  Future<SessionStatus> bootstrapSession();

  /// ใส่ PIN เพื่อขอ step_up_token (เข้าเมนู sensitive)
  Future<void> stepUp(String pin);

  /// เปลี่ยน PIN — ต้องกรอก PIN เดิมถูกก่อน สำเร็จแล้วจะได้ step_up_token ใหม่มาด้วย
  Future<void> changePin({required String oldPin, required String newPin});

  /// ออกจากระบบ: revoke refresh_token ฝั่ง server แล้วล้าง local session เสมอ
  Future<void> logout();

  /// ล้าง session ทั้งหมด (logout เอง หรือโดนเด้ง)
  Future<void> clearSession();

  bool get hasValidStepUp;
  Future<TermsOfServiceCurrentResponse> getCurrentPolicy();
  Future<void> acceptPolicyPresignup(
    String version,
  ); // เพิ่มใน AuthRepository (interface) — version เปลี่ยนจาก int -> String (2026-08-20)
  Future<void> forgotPinVerifyIdCard(String idCard);
  Future<void> forgotPinVerifyMemberId(String memId);

  /// คืน matched — false แปลว่าต้องถ่ายใหม่ (ไม่ได้ token ไปต่อ)
  Future<bool> forgotPinVerifyPhoto({
    required String ocrIdCard,
    required String imageBase64,
  });

  /// step D ของ flow ลืม PIN: สั่งส่ง OTP — เรียกซ้ำได้ = ขอรหัสใหม่
  Future<({String phoneMasked, int expiresIn})> forgotPinRequestOtp();

  /// step E: ยืนยัน OTP -> ได้ provisionToken ไปตั้ง PIN ใหม่
  Future<String> forgotPinVerifyOtp(String otp);
}
