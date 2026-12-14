/// สำหรับ POST /home/overview (step_up_token) ไม่มี request field พิเศษ (เหมือน RecentActivity)
class OverviewSegmentData {
  final String key; // "account" | "share" | "loan"
  final String label; // "บัญชี" | "หุ้น" | "สินเชื่อ"
  final double amount; // จำนวนเงิน (บาท)
  final double percent; // 0-100
  final String? displayText; // เฉพาะ loan เช่น "5/12 งวด" — ถ้ามี ใช้แทน percent ตรงๆ

  const OverviewSegmentData({
    required this.key,
    required this.label,
    required this.amount,
    required this.percent,
    this.displayText,
  });

  factory OverviewSegmentData.fromJson(Map<String, dynamic> json) {
    return OverviewSegmentData(
      key: json['key'] as String,
      label: json['label'] as String,
      amount: (json['amount'] as num).toDouble(),
      percent: (json['percent'] as num).toDouble(),
      displayText: json['display_text'] as String?,
    );
  }
}

class OverviewData {
  // segment "สินเชื่อ" จะไม่มีใน list ถ้า user ไม่มีสัญญาที่ยังไม่ปิด (backend กรองให้แล้ว)
  final List<OverviewSegmentData> segments;
  const OverviewData(this.segments);

  factory OverviewData.fromJson(Map<String, dynamic> json) {
    final list = (json['segments'] as List<dynamic>)
        .map((e) => OverviewSegmentData.fromJson(e as Map<String, dynamic>))
        .toList();
    return OverviewData(list);
  }
}
