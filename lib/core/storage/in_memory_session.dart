import 'package:ameenx/data/models/home_background_models.dart';
import 'package:injectable/injectable.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

@lazySingleton
class InMemorySession {
  String? identityChainToken; // signup flow (step1-4)
  String?
  forgotPinChainToken; // ✅ ใหม่ — forgot-pin flow (step A-B) แยกจาก signup เด็ดขาด
  String? provisionToken;

  /// อ้างอิงคำขอ OTP ครั้งล่าสุด (= id แถวใน app_otp_logs) ใช้ตอน verify
  /// ⚠️ ไม่ใช่ token ของ SMS gateway — ตัวนั้นอยู่ฝั่ง server เท่านั้น
  String? otpRef;
  String? accessToken;
  String? stepUpToken;
  String? cachedGreetingName;

  /// เลขสมาชิก (mem_id) — แคชคู่กับชื่อ ใช้พิมพ์ลงใบเสร็จโดยไม่ต้องยิง API ซ้ำ
  String? cachedMemberNo;

  // แคชรูปพื้นหลัง Welcome (รวมข้อความ 3 บรรทัด) ไว้ในเซสชันนี้ กันยิง API ซ้ำ + กันรูปกระพริบตอนเด้งกลับมา
  HomeBackgroundItem? cachedHomeBackground;
  String? get cachedHomeBackgroundUrl => cachedHomeBackground?.imageUrl;

  DateTime? _stepUpExpiresAt;

  void setIdentityChainToken(String token) => identityChainToken = token;
  void clearIdentityChain() {
    identityChainToken = null;
    otpRef = null; // otpRef ผูกกับ chain ตัวนี้ ทิ้งพร้อมกันเสมอ
  }

  void setForgotPinChainToken(String token) =>
      forgotPinChainToken = token; // ✅ ใหม่
  void clearForgotPinChain() {
    forgotPinChainToken = null;
    otpRef = null; // otpRef ผูกกับ chain ตัวนี้ ทิ้งพร้อมกันเสมอ
  }

  void setAccessToken(String token) => accessToken = token;
  void setCachedGreetingName(String name) => cachedGreetingName = name;
  void setCachedMemberNo(String memberNo) => cachedMemberNo = memberNo;
  void setCachedHomeBackground(HomeBackgroundItem item) =>
      cachedHomeBackground = item;

  void setStepUpToken(String token) {
    stepUpToken = token;
    try {
      _stepUpExpiresAt = JwtDecoder.getExpirationDate(token);
    } catch (_) {
      _stepUpExpiresAt = DateTime.now();
    }
  }

  void setProvisionToken(String token) => provisionToken = token;

  void setOtpRef(String ref) => otpRef = ref;
  void clearOtpRef() => otpRef = null;

  bool get hasAccessToken => accessToken != null && accessToken!.isNotEmpty;

  bool get hasStepUpToken =>
      stepUpToken != null &&
      stepUpToken!.isNotEmpty &&
      _stepUpExpiresAt != null &&
      DateTime.now().isBefore(_stepUpExpiresAt!);

  void clear() {
    identityChainToken = null;
    forgotPinChainToken = null; // ✅ อย่าลืมล้างด้วย (บทเรียนจากที่พลาดมาก่อน)
    otpRef = null;
    provisionToken = null;
    accessToken = null;
    stepUpToken = null;
    cachedGreetingName = null;
    cachedMemberNo = null;
    _stepUpExpiresAt = null;
  }

  void clearStepUp() {
    stepUpToken = null;
    _stepUpExpiresAt = null;
  }
}
