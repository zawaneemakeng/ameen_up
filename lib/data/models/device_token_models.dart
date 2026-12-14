/// Request/response ของ POST /device-tokens/register
class RegisterDeviceTokenRequest {
  final String fcmToken;
  final String platform; // "android" | "ios"

  const RegisterDeviceTokenRequest({
    required this.fcmToken,
    required this.platform,
  });

  Map<String, dynamic> toJson() => {
        'fcm_token': fcmToken,
        'platform': platform,
      };
}

class RegisterDeviceTokenResponse {
  final bool registered;

  const RegisterDeviceTokenResponse({required this.registered});

  factory RegisterDeviceTokenResponse.fromJson(Map<String, dynamic> json) {
    return RegisterDeviceTokenResponse(
      registered: json['registered'] as bool,
    );
  }
}
