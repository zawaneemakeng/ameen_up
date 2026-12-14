import 'package:ameenx/data/models/terms_of_service_models.dart';

/// "ข้อตกลงฉบับใหม่" สำหรับสมาชิกที่ login แล้ว — คนละชุดกับ AuthRepository ที่ใช้ตอนสมัครใหม่
abstract class PolicyUpdateRepository {
  /// เช็คว่ายอมรับ version ล่าสุดแล้วหรือยัง (พร้อมเนื้อหา version ปัจจุบัน)
  Future<TermsOfServiceStatusResponse> getStatus();

  /// ยอมรับ version ที่ระบุ — โยน PolicyVersionMismatchException ถ้ามี version ใหม่กว่าประกาศทับไปแล้ว
  Future<void> accept(String version);
}
