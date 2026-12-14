/// ⚠️ subclass ต้องใช้ named super parameter (`super.message`) เท่านั้น ห้าม positional
sealed class AppException implements Exception {
  final String message;
  const AppException({required this.message});

  @override
  String toString() => message;
}

/// 401 จาก /auth/refresh เพราะ refresh_token ถูก revoke แล้ว (โดนเด้งจากอุปกรณ์อื่น)
class RefreshTokenRevokedException extends AppException {
  const RefreshTokenRevokedException({super.message = 'กรุณายืนยันตัวตนใหม่'});
}

/// 401 จาก /auth/refresh เพราะ refresh_token หมดอายุ
class RefreshTokenExpiredException extends AppException {
  const RefreshTokenExpiredException({
    super.message = 'เซสชันหมดอายุ กรุณายืนยันตัวตนใหม่',
  });
}

/// 401 จาก /auth/refresh เพราะไม่พบ token ในระบบ (ผิดปกติ/ถูกแก้ไข)
class RefreshTokenInvalidException extends AppException {
  const RefreshTokenInvalidException({super.message = 'token ไม่ถูกต้อง'});
}

/// 401 จาก /auth/verify-identity เพราะข้อมูลไม่ตรงกับ Member
class MemberNotFoundException extends AppException {
  const MemberNotFoundException({super.message = 'ข้อมูลไม่ถูกต้อง'});
}

/// 401 provision_token ไม่ถูกต้อง/หมดอายุ ตอนกด set-pin -> ต้องกลับไปเริ่ม verify-identity ใหม่
class ProvisionTokenInvalidException extends AppException {
  const ProvisionTokenInvalidException({
    super.message = 'เซสชันตั้ง PIN หมดอายุ กรุณายืนยันตัวตนใหม่อีกครั้ง',
  });
}

/// 401 access_token ไม่ถูกต้อง/หมดอายุ ตอนกด step-up
class AccessTokenInvalidException extends AppException {
  const AccessTokenInvalidException({
    super.message = 'เซสชันหมดอายุ กรุณาเข้าสู่ระบบใหม่',
  });
}

/// 401 จาก /auth/change-pin — PIN เดิม (old_pin) ที่กรอกมาไม่ตรงกับที่เก็บไว้
class InvalidCurrentPinException extends AppException {
  const InvalidCurrentPinException({super.message = 'PIN เดิมไม่ถูกต้อง'});
}

/// 422 จาก /auth/change-pin — new_pin ซ้ำกับ old_pin เป๊ะ (ไม่ได้ "เปลี่ยน" จริง)
class SamePinException extends AppException {
  const SamePinException({super.message = 'PIN ใหม่ต้องไม่ซ้ำกับ PIN เดิม'});
}

/// 401 PIN ไม่ถูกต้อง ตอน step-up
class InvalidPinException extends AppException {
  const InvalidPinException({super.message = 'PIN ไม่ถูกต้อง'});
}

/// 403 จาก /auth/step-up หรือ /auth/change-pin — PIN ผิดครบ 5 ครั้ง backend เคลียร์ pin_hash + revoke token ทั้งหมด ต้องยืนยันตัวตนใหม่ทั้งชุด
class PinLockedException extends AppException {
  const PinLockedException({
    super.message =
        'PIN ผิดครบ 5 ครั้ง เพื่อความปลอดภัยของท่าน กรุณายืนยันตัวตนใหม่อีกครั้ง',
  });
}

/// 422 จาก set-pin เพราะ PIN ไม่ผ่าน policy (เช่น เลขเรียง/ซ้ำ)
class PinPolicyException extends AppException {
  const PinPolicyException(String message) : super(message: message);
}

/// 429 rate limit เกิน — [retryAfter] มาจาก header `Retry-After` ไม่เกิน 60 วินาที
///
/// ⚠️ ห้ามนับเป็น "กรอกผิด" ใน bloc — ผู้ใช้แค่ยิงถี่ ยังไม่ได้กรอกผิดอะไร
/// ถ้านับรวมจะโดนบังคับเริ่ม flow ใหม่ทั้งที่ไม่ได้ทำอะไรผิด
class RateLimitedException extends AppException {
  final Duration retryAfter;

  const RateLimitedException({
    super.message = 'คุณทำรายการถี่เกินไป กรุณารอสักครู่แล้วลองใหม่',
    this.retryAfter = const Duration(seconds: 60),
  });

  /// ใส่วินาทีที่ต้องรอลงในข้อความเลย เผื่อหน้าที่ยังไม่มี UI นับถอยหลัง
  factory RateLimitedException.after(Duration wait) => RateLimitedException(
    message: 'คุณทำรายการถี่เกินไป กรุณารออีก ${wait.inSeconds} วินาที',
    retryAfter: wait,
  );
}

/// ปัญหาเครือข่าย/timeout ทั่วไป ไม่เกี่ยวกับ business logic
class NetworkException extends AppException {
  const NetworkException({
    super.message = 'เชื่อมต่อไม่ได้ กรุณาตรวจสอบอินเทอร์เน็ตแล้วลองใหม่',
  });
}

/// 502/503/504 ปิดปรับปรุง/nginx ตอบแทน — ต่างจาก [ServerErrorException] ตรงที่
/// ลองใหม่ทีหลังแล้วหาย ไม่ต้องให้ผู้ใช้ติดต่อใคร
class ServerMaintenanceException extends AppException {
  const ServerMaintenanceException({
    super.message = 'แอปปิดปรับปรุงชั่วคราว กรุณาลองใหม่อีกครั้งในภายหลัง',
  });
}

/// 5xx อื่น (ส่วนใหญ่ 500) — server พังจริง ไม่ใช่ต่อไม่ติด
///
/// ⚠️ อย่ารวมกับ [NetworkException] — ผู้ใช้จะไปนั่งแก้ wifi ทั้งที่เน็ตไม่ผิดอะไร
class ServerErrorException extends AppException {
  const ServerErrorException({
    super.message = 'แอปขัดข้อง กรุณาลองใหม่อีกครั้ง',
  });
}

/// error อื่น ๆ ที่ไม่เข้าเคสด้านบน (parse error, status แปลกๆ ฯลฯ)
class UnknownAppException extends AppException {
  const UnknownAppException({
    super.message = 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
  });
}

/// 503 จาก /line-link/create-code — server ยังไม่ตั้งค่า LINE OA
///
/// ⚠️ หน้าจอไม่ควรโชว์ปุ่ม "ลองใหม่" กดกี่ครั้งก็ไม่หาย ต้องให้สหกรณ์ตั้ง
/// LINE_OA_BASIC_ID ก่อน
class LineNotConfiguredException extends AppException {
  const LineNotConfiguredException({
    super.message =
        'ระบบแจ้งเตือนผ่าน LINE ยังไม่พร้อมใช้งาน กรุณาติดต่อสหกรณ์',
  });
}

/// 404 จาก /member/me หรือ /member/me/detail — login สำเร็จแล้วแต่หา profile ไม่เจอ (คนละเคสกับ MemberNotFoundException)
class MemberProfileNotFoundException extends AppException {
  const MemberProfileNotFoundException({super.message = 'ไม่พบข้อมูลสมาชิก'});
}

/// 401 จาก /member/me/detail เพราะ step_up_token หมดอายุ/ไม่ถูกต้อง (แค่ต้องใส่ PIN ใหม่ ไม่ต้อง login ใหม่ทั้งหมด)
class StepUpTokenInvalidException extends AppException {
  const StepUpTokenInvalidException({
    super.message = 'กรุณายืนยัน PIN อีกครั้งเพื่อดูข้อมูลนี้',
  });
}

/// 401 จาก /auth/verify-otp — OTP ไม่ถูกต้อง
class InvalidOtpException extends AppException {
  const InvalidOtpException({super.message = 'OTP ไม่ถูกต้อง'});
}

/// 410 จาก /auth/verify-otp หรือ /auth/forgot-pin/verify-otp — OTP หมดอายุ/ถูกใช้ไปแล้ว
/// ต่างจาก InvalidOtpException ตรงที่กรอกซ้ำไม่ช่วย ต้องกดขอรหัสใหม่เท่านั้น
class OtpExpiredException extends AppException {
  const OtpExpiredException({
    super.message = 'รหัส OTP หมดอายุแล้ว กรุณากดขอรหัสใหม่',
  });
}

/// 502 จาก /auth/request-otp — ยิงถึง backend แล้วแต่ SMS gateway ส่งไม่สำเร็จ
class OtpSendFailedException extends AppException {
  const OtpSendFailedException({
    super.message = 'ส่ง OTP ไม่สำเร็จ กรุณาลองใหม่อีกครั้ง',
  });
}

/// 401 จาก /auth/verify-birth-phone — วันเกิดที่กรอกไม่ตรงกับ dmy_birth ในระบบ (เบอร์โทรยังไม่ได้เช็ค)
class BirthDateMismatchException extends AppException {
  const BirthDateMismatchException({super.message = 'วันเกิดไม่ถูกต้อง'});
}

/// 401 จาก /auth/verify-birth-phone — วันเกิดตรง แต่เบอร์โทรไม่ตรงกับที่ลงทะเบียน
///
/// ⚠️ ตั้งใจไม่ให้กรอกใหม่แล้วลุ้น — เบอร์ในระบบเก่า/ผิด ต้องให้สหกรณ์แก้ให้เท่านั้น
/// ([BirthPhoneEntryBloc] จึงโชว์เป็น bottom sheet ไม่ใช่ error ใต้ช่องกรอก)
class PhoneMismatchException extends AppException {
  const PhoneMismatchException({
    super.message = 'กรุณาติดต่อสหกรณ์เพื่ออัพเดตข้อมูล 075-344443',
  });
}

/// 401 จาก /auth/verify-birth-phone — ข้อมูลถูกต้องหมดแต่ไม่มีเบอร์โทรบันทึกไว้ ต้องติดต่อเจ้าหน้าที่ ไม่ใช่กรอกใหม่
class PhoneNotRegisteredException extends AppException {
  const PhoneNotRegisteredException({
    super.message =
        'ไม่พบเบอร์โทรศัพท์ กรุณาติดต่อเจ้าหน้าที่เพื่ออัปเดตเบอร์โทรศัพท์',
  });
}

/// 409 จาก /policy/accept-presignup หรือ /policy/accept — version ที่กดยอมรับไม่ใช่ version ล่าสุดแล้ว
class PolicyVersionMismatchException extends AppException {
  const PolicyVersionMismatchException({
    super.message = 'เนื้อหาที่ท่านเห็นไม่ใช่ฉบับล่าสุด กรุณาโหลดใหม่อีกครั้ง',
  });
}

/// 404 — ยังไม่มี policy เผยแพร่เลย (ควรไม่เกิดใน production แต่กันไว้)
class PolicyNotFoundException extends AppException {
  const PolicyNotFoundException({super.message = 'ไม่พบข้อตกลงและนโยบาย'});
}

/// 404 จาก /news/{id} — ไม่พบข่าวนี้ (ถูกลบ/unpublish ไปแล้ว)
class NewsNotFoundException extends AppException {
  const NewsNotFoundException({super.message = 'ไม่พบข่าวนี้'});
}

/// 404 จาก /shares/dividend — ยังไม่มีข้อมูลปันผล ไม่ใช่ error ผิดปกติ ให้โชว์ empty state แทน error view
class DividendNotFoundException extends AppException {
  const DividendNotFoundException({super.message = 'ยังไม่มีข้อมูลเงินปันผล'});
}

/// 401 จาก step 1/2/4 ของ chain — bearer token step ก่อนหน้าหมดอายุ/ไม่ถูกต้อง ต้องพา user กลับไปเริ่ม verify-id-card ใหม่ทั้งหมด
class ChainTokenInvalidException extends AppException {
  const ChainTokenInvalidException({
    super.message = 'เซสชันหมดอายุ กรุณายืนยันตัวตนใหม่อีกครั้ง',
  });
}
