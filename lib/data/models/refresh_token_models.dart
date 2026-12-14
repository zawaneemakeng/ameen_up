/// ตรงกับ `schemas/auth.py -> RefreshTokenRequest`
class RefreshTokenRequest {
  final String refreshToken;

  const RefreshTokenRequest({required this.refreshToken});

  Map<String, dynamic> toJson() => {'refresh_token': refreshToken};
}

/// ตรงกับ `schemas/auth.py -> RefreshTokenResponseData`
class RefreshTokenResponseData {
  final String accessToken;
  final String tokenType;

  const RefreshTokenResponseData({
    required this.accessToken,
    this.tokenType = 'bearer',
  });

  factory RefreshTokenResponseData.fromJson(Map<String, dynamic> json) =>
      RefreshTokenResponseData(
        accessToken: json['access_token'] as String,
        tokenType: json['token_type'] as String? ?? 'bearer',
      );
}
