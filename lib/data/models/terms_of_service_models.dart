// version เป็น String (varchar50) ตามโครงสร้างจริงใน DB

class TermsOfServiceCurrentResponse {
  final String version;
  final String title;
  final String content;

  const TermsOfServiceCurrentResponse({
    required this.version,
    required this.title,
    required this.content,
  });

  factory TermsOfServiceCurrentResponse.fromJson(Map<String, dynamic> json) {
    return TermsOfServiceCurrentResponse(
      version: json['version'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
    );
  }
}

class AcceptPresignupRequest {
  final String version;
  const AcceptPresignupRequest({required this.version});

  Map<String, dynamic> toJson() => {'version': version};
}

class AcceptPresignupResponse {
  final String policyAcceptToken;
  const AcceptPresignupResponse({required this.policyAcceptToken});

  factory AcceptPresignupResponse.fromJson(Map<String, dynamic> json) {
    return AcceptPresignupResponse(
      policyAcceptToken: json['policy_accept_token'] as String,
    );
  }
}

/// สำหรับ POST /terms-of-service/status — เช็คว่ายอมรับ version ล่าสุดหรือยัง ถ้ายังจะได้เนื้อหา version ปัจจุบันมาด้วย ไม่ต้องยิง /current ซ้ำ
class TermsOfServiceStatusResponse {
  /// false = ยังไม่เคยยอมรับ version ปัจจุบัน (ถ้า require_reacceptance=false backend จะคืน true เสมอ)
  final bool upToDate;
  final String currentVersion;
  final String currentTitle;
  final String currentContent;

  const TermsOfServiceStatusResponse({
    required this.upToDate,
    required this.currentVersion,
    required this.currentTitle,
    required this.currentContent,
  });

  factory TermsOfServiceStatusResponse.fromJson(Map<String, dynamic> json) {
    return TermsOfServiceStatusResponse(
      upToDate: json['up_to_date'] as bool,
      currentVersion: json['current_version'] as String,
      currentTitle: json['current_title'] as String,
      currentContent: json['current_content'] as String,
    );
  }
}

/// สำหรับ POST /terms-of-service/accept — ยอมรับ version ใหม่ตอนมีอัปเดต (ต่างจาก accept-presignup ที่ใช้ตอนยังไม่มี user)
class AcceptPolicyRequest {
  final String version;
  const AcceptPolicyRequest({required this.version});

  Map<String, dynamic> toJson() => {'version': version};
}
