/// ตรงกับ `schemas/auth_schema.py -> ChangePinRequest`
class ChangePinRequest {
  final String oldPin;
  final String newPin;

  const ChangePinRequest({required this.oldPin, required this.newPin});

  Map<String, dynamic> toJson() => {'old_pin': oldPin, 'new_pin': newPin};
}

/// ตรงกับ `schemas/auth_schema.py -> ChangePinResponseData` — ได้ step_up_token ใหม่กลับมาด้วย
class ChangePinResponseData {
  final String stepUpToken;

  const ChangePinResponseData({required this.stepUpToken});

  factory ChangePinResponseData.fromJson(Map<String, dynamic> json) =>
      ChangePinResponseData(stepUpToken: json['step_up_token'] as String);
}
