/// ตรงกับ `schemas/auth.py -> SetPinRequest` (pin ต้อง 6 หลักเป๊ะ — validate ด้วย AuthFieldValidators.validatePin)
class SetPinRequest {
  final String pin;

  const SetPinRequest({required this.pin});

  Map<String, dynamic> toJson() => {'pin': pin};
}

/// ตรงกับ `schemas/auth.py -> TokenResponseData`
class TokenResponseData {
  final String accessToken;
  final String refreshToken;
  final String tokenType;

  const TokenResponseData({
    required this.accessToken,
    required this.refreshToken,
    this.tokenType = 'bearer',
  });

  factory TokenResponseData.fromJson(Map<String, dynamic> json) =>
      TokenResponseData(
        accessToken: json['access_token'] as String,
        refreshToken: json['refresh_token'] as String,
        tokenType: json['token_type'] as String? ?? 'bearer',
      );
}
