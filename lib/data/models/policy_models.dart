class PolicyCurrentResponse {
  final int version;
  final String title;
  final String content;

  const PolicyCurrentResponse({
    required this.version,
    required this.title,
    required this.content,
  });

  factory PolicyCurrentResponse.fromJson(Map<String, dynamic> json) {
    return PolicyCurrentResponse(
      version: json['version'] as int,
      title: json['title'] as String,
      content: json['content'] as String,
    );
  }
}

class AcceptPresignupRequest {
  final int version;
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
