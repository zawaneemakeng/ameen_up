// ---------------- step 1: id_card เดี่ยว ----------------
class VerifyIdCardRequest {
  final String idCard;
  const VerifyIdCardRequest({required this.idCard});

  Map<String, dynamic> toJson() => {'id_card': idCard};
}

class VerifyIdCardResponseData {
  final String idCardVerifyToken;
  const VerifyIdCardResponseData({required this.idCardVerifyToken});

  factory VerifyIdCardResponseData.fromJson(Map<String, dynamic> json) {
    return VerifyIdCardResponseData(
      idCardVerifyToken: json['id_card_verify_token'] as String,
    );
  }
}

// ---------------- step 2: mem_id ----------------
class VerifyMemberIdRequest {
  final String memId;
  const VerifyMemberIdRequest({required this.memId});

  Map<String, dynamic> toJson() => {'mem_id': memId};
}

class VerifyMemberIdResponseData {
  final String memberVerifyToken;
  const VerifyMemberIdResponseData({required this.memberVerifyToken});

  factory VerifyMemberIdResponseData.fromJson(Map<String, dynamic> json) {
    return VerifyMemberIdResponseData(
      memberVerifyToken: json['member_verify_token'] as String,
    );
  }
}

// ---------------- step 3: วันเกิด + เบอร์โทร ----------------
class VerifyBirthPhoneRequest {
  final String birthDate; // 'YYYY-MM-DD'
  final String mobileTel;

  const VerifyBirthPhoneRequest({
    required this.birthDate,
    required this.mobileTel,
  });

  Map<String, dynamic> toJson() => {
    'birth_date': birthDate,
    'mobile_tel': mobileTel,
  };
}

class VerifyBirthPhoneResponseData {
  final String identityVerifyToken;

  /// มีค่าเฉพาะบัญชี demo ของทีมตรวจแอป — ได้มาแล้วให้ข้าม step ถ่ายรูปบัตร
  /// ไปหน้า OTP ได้เลย (ผู้ตรวจไม่มีบัตรประชาชนไทยให้ถ่าย) ปกติเป็น null
  final String? photoVerifyToken;

  const VerifyBirthPhoneResponseData({
    required this.identityVerifyToken,
    this.photoVerifyToken,
  });

  factory VerifyBirthPhoneResponseData.fromJson(Map<String, dynamic> json) {
    return VerifyBirthPhoneResponseData(
      identityVerifyToken: json['identity_verify_token'] as String,
      photoVerifyToken: json['photo_verify_token'] as String?,
    );
  }
}

// ---------------- step 4: ถ่ายรูปบัตร + OCR ----------------
class VerifyIdCardPhotoRequest {
  final String ocrIdCard;
  final String imageBase64;

  const VerifyIdCardPhotoRequest({
    required this.ocrIdCard,
    required this.imageBase64,
  });

  Map<String, dynamic> toJson() => {
    'ocr_id_card': ocrIdCard,
    'image_base64': imageBase64,
  };
}

class VerifyIdCardPhotoResponseData {
  final String photoVerifyToken;
  final bool matched;

  const VerifyIdCardPhotoResponseData({
    required this.photoVerifyToken,
    required this.matched,
  });

  factory VerifyIdCardPhotoResponseData.fromJson(Map<String, dynamic> json) {
    return VerifyIdCardPhotoResponseData(
      photoVerifyToken: json['photo_verify_token'] as String,
      matched: json['matched'] as bool,
    );
  }
}

// ---------------- step 5: OTP ----------------
/// ผลของ /auth/request-otp (step 5a) — ใช้ร่วมโครงเดียวกับ flow ลืม PIN
class RequestOtpResponseData {
  /// อ้างอิงคำขอ OTP ครั้งนี้ ต้องส่งกลับตอน verify (token จริงของ gateway ไม่ออกจาก server)
  final String otpRef;

  /// เลขอ้างอิงโชว์คู่ช่องกรอก — project ปัจจุบันไม่ได้เปิดใช้ ค่าจะเป็น '' เสมอ
  final String refCode;

  /// เบอร์ปลายทางที่ปิดไว้ เช่น 'xxx-xxx-5164'
  final String phoneMasked;

  /// อายุ OTP (วินาที) — เอาไปตั้งนาฬิกานับถอยหลังฝั่ง UI
  final int expiresIn;

  const RequestOtpResponseData({
    required this.otpRef,
    required this.refCode,
    required this.phoneMasked,
    required this.expiresIn,
  });

  factory RequestOtpResponseData.fromJson(Map<String, dynamic> json) {
    return RequestOtpResponseData(
      otpRef: json['otp_ref'] as String,
      refCode: json['ref_code'] as String? ?? '',
      phoneMasked: json['phone_masked'] as String? ?? '',
      expiresIn: json['expires_in'] as int? ?? 300,
    );
  }
}

class VerifyOtpRequest {
  final String otp;
  final String deviceId;

  /// ได้มาจาก /auth/request-otp — null ได้ (backend จะ fallback ไปหาคำขอล่าสุดของสมาชิกคนนี้)
  final String? otpRef;

  const VerifyOtpRequest({
    required this.otp,
    required this.deviceId,
    this.otpRef,
  });

  Map<String, dynamic> toJson() => {
    'otp': otp,
    'device_id': deviceId,
    if (otpRef != null && otpRef!.isNotEmpty) 'otp_ref': otpRef,
  };
}

class VerifyOtpResponseData {
  final String provisionToken;
  final bool isNewUser;

  const VerifyOtpResponseData({
    required this.provisionToken,
    required this.isNewUser,
  });

  factory VerifyOtpResponseData.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponseData(
      provisionToken: json['provision_token'] as String,
      isNewUser: json['is_new_user'] as bool,
    );
  }
}
