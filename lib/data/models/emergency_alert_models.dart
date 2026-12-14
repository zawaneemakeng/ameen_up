class EmergencyAlertItem {
  final String id;
  final String title;
  final String message;
  final String? alertType;
  final DateTime endAt;

  const EmergencyAlertItem({
    required this.id,
    required this.title,
    required this.message,
    this.alertType,
    required this.endAt,
  });

  factory EmergencyAlertItem.fromJson(Map<String, dynamic> json) {
    return EmergencyAlertItem(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      alertType: json['alert_type'] as String?,
      endAt: DateTime.parse(json['end_at'] as String),
    );
  }
}

class EmergencyAlertListResponse {
  final List<EmergencyAlertItem> items;
  const EmergencyAlertListResponse({required this.items});

  factory EmergencyAlertListResponse.fromJson(Map<String, dynamic> json) {
    return EmergencyAlertListResponse(
      items: (json['items'] as List)
          .map((e) => EmergencyAlertItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
