import 'verify_identity_models.dart';

/// response ของ /auth/forgot-pin/request-otp — โครงเหมือน /auth/request-otp เป๊ะ
/// จึง reuse class เดิม ไม่สร้างตัวซ้ำให้ต้องตามแก้ 2 ที่
typedef ForgotPinRequestOtpResponse = RequestOtpResponseData;

class ForgotPinIdCardRequest {
  final String idCard;
  const ForgotPinIdCardRequest({required this.idCard});
  Map<String, dynamic> toJson() => {'id_card': idCard};
}

class ForgotPinIdCardResponse {
  final String forgotPinIdCardToken;
  const ForgotPinIdCardResponse({required this.forgotPinIdCardToken});

  factory ForgotPinIdCardResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPinIdCardResponse(
      forgotPinIdCardToken: json['forgot_pin_id_card_token'] as String,
    );
  }
}

class ForgotPinMemberIdRequest {
  final String memId;
  const ForgotPinMemberIdRequest({required this.memId});
  Map<String, dynamic> toJson() => {'mem_id': memId};
}

class ForgotPinMemberIdResponse {
  final String forgotPinMemberToken;
  const ForgotPinMemberIdResponse({required this.forgotPinMemberToken});

  factory ForgotPinMemberIdResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPinMemberIdResponse(
      forgotPinMemberToken: json['forgot_pin_member_token'] as String,
    );
  }
}

class ForgotPinPhotoRequest {
  final String ocrIdCard;
  final String imageBase64;
  final String deviceId;

  const ForgotPinPhotoRequest({
    required this.ocrIdCard,
    required this.imageBase64,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() => {
    'ocr_id_card': ocrIdCard,
    'image_base64': imageBase64,
    'device_id': deviceId,
  };
}

/// ⚠️ เปลี่ยนจากเดิม (2026-08-28): เดิม step C คืน provision_token ให้ไปตั้ง PIN ได้เลย
/// ตอนนี้คืน forgot_pin_photo_token ไปขอ OTP ต่อ (step D) — provision_token ย้ายไปออกที่ step E
class ForgotPinPhotoResponse {
  final String forgotPinPhotoToken; // '' ถ้า matched=false
  final bool matched;

  const ForgotPinPhotoResponse({
    required this.forgotPinPhotoToken,
    required this.matched,
  });

  factory ForgotPinPhotoResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPinPhotoResponse(
      forgotPinPhotoToken: json['forgot_pin_photo_token'] as String,
      matched: json['matched'] as bool,
    );
  }
}

class ForgotPinVerifyOtpRequest {
  final String otp;
  final String deviceId;
  final String? otpRef;

  const ForgotPinVerifyOtpRequest({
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

class ForgotPinVerifyOtpResponse {
  final String provisionToken;

  const ForgotPinVerifyOtpResponse({required this.provisionToken});

  factory ForgotPinVerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return ForgotPinVerifyOtpResponse(
      provisionToken: json['provision_token'] as String,
    );
  }
}
