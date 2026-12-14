/// ตรงกับ `schemas/auth.py -> StepUpRequest`
class StepUpRequest {
  final String pin;

  const StepUpRequest({required this.pin});

  Map<String, dynamic> toJson() => {'pin': pin};
}

/// ตรงกับ `schemas/auth.py -> StepUpResponseData`
class StepUpResponseData {
  final String stepUpToken;

  const StepUpResponseData({required this.stepUpToken});

  factory StepUpResponseData.fromJson(Map<String, dynamic> json) =>
      StepUpResponseData(stepUpToken: json['step_up_token'] as String);
}
