/// POST /notification-settings/* — สวิตช์เปิด/ปิดแจ้งเตือนรายสมาชิก (ไม่มีหมวด SECURITY โดยตั้งใจ ห้ามเพิ่มทีหลัง)
class NotificationSetting {
  /// สวิตช์รวม — ปิดแล้วปิดหมดทุกหมวด
  final bool pushEnabled;

  final bool newsEnabled; // ข่าวสารและประกาศ
  final bool accountEnabled; // ความเคลื่อนไหวบัญชี/หุ้น/สินเชื่อ
  final bool termsEnabled; // ข้อตกลงและนโยบาย

  const NotificationSetting({
    required this.pushEnabled,
    required this.newsEnabled,
    required this.accountEnabled,
    required this.termsEnabled,
  });

  factory NotificationSetting.fromJson(Map<String, dynamic> json) {
    return NotificationSetting(
      pushEnabled: json['push_enabled'] as bool,
      newsEnabled: json['news_enabled'] as bool,
      accountEnabled: json['account_enabled'] as bool,
      termsEnabled: json['terms_enabled'] as bool,
    );
  }

  NotificationSetting copyWith({
    bool? pushEnabled,
    bool? newsEnabled,
    bool? accountEnabled,
    bool? termsEnabled,
  }) {
    return NotificationSetting(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      newsEnabled: newsEnabled ?? this.newsEnabled,
      accountEnabled: accountEnabled ?? this.accountEnabled,
      termsEnabled: termsEnabled ?? this.termsEnabled,
    );
  }
}

/// ส่งเฉพาะสวิตช์ที่เปลี่ยน (null = ไม่แตะค่าเดิมฝั่ง server กันเขียนทับจากเครื่องอื่น)
class UpdateNotificationSettingRequest {
  final bool? pushEnabled;
  final bool? newsEnabled;
  final bool? accountEnabled;
  final bool? termsEnabled;

  const UpdateNotificationSettingRequest({
    this.pushEnabled,
    this.newsEnabled,
    this.accountEnabled,
    this.termsEnabled,
  });

  Map<String, dynamic> toJson() => {
    if (pushEnabled != null) 'push_enabled': pushEnabled,
    if (newsEnabled != null) 'news_enabled': newsEnabled,
    if (accountEnabled != null) 'account_enabled': accountEnabled,
    if (termsEnabled != null) 'terms_enabled': termsEnabled,
  };
}
