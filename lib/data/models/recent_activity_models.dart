/// สำหรับ POST /home/recent-activity (step_up_token) — รวม 3 หมวด (บัญชี/สินเชื่อ/หุ้น) เป็น 12 รายการล่าสุด ไม่ fix โควตาต่อหมวด
enum RecentActivityCategory { account, loan, share, unknown }

RecentActivityCategory _parseCategory(String value) {
  switch (value) {
    case 'account':
      return RecentActivityCategory.account;
    case 'loan':
      return RecentActivityCategory.loan;
    case 'share':
      return RecentActivityCategory.share;
    default:
      return RecentActivityCategory.unknown;
  }
}

class RecentActivityItem {
  final RecentActivityCategory category;
  final DateTime? date;
  final double? amount; // บวก = ฝาก/ชำระ, ลบ = ถอนเงิน
  final String label;
  final String? reference; // account_no / lcont_id / full_mem_no (หุ้น, 10 หลัก)

  /// ---- บัญชี/หุ้น เท่านั้น (สินเชื่อไม่มียอดคงเหลือรายรายการ) ----
  /// บัญชี = ยอดคงเหลือหลังทำรายการ, หุ้น = หุ้นสะสมหลังรายการ (shr_sum_bth)
  final double? balance;

  /// nobook_cause (เฉพาะบัญชี) — backend ส่งมาเฉพาะตอนไม่ซ้ำกับ label
  final String? detail;

  /// ---- เฉพาะ category == share — ใช้สร้าง SharePaymentItem ตอนกดเปิดใบเสร็จ ----
  /// หมวดอื่น backend ส่ง null เสมอทั้งหมด
  final String? shareSlipNo;
  final String? shareTmpYear;
  final String? shareTmpMonth;
  final int? shareQty;
  final String? shareBrNo;
  final String? shareBrName;

  const RecentActivityItem({
    required this.category,
    this.date,
    this.amount,
    required this.label,
    this.reference,
    this.balance,
    this.detail,
    this.shareSlipNo,
    this.shareTmpYear,
    this.shareTmpMonth,
    this.shareQty,
    this.shareBrNo,
    this.shareBrName,
  });

  factory RecentActivityItem.fromJson(Map<String, dynamic> json) {
    return RecentActivityItem(
      category: _parseCategory(json['category'] as String),
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : null,
      amount: (json['amount'] as num?)?.toDouble(),
      label: json['label'] as String,
      reference: json['reference'] as String?,
      balance: (json['balance'] as num?)?.toDouble(),
      detail: json['detail'] as String?,
      shareSlipNo: json['share_slip_no'] as String?,
      shareTmpYear: json['share_tmp_year'] as String?,
      shareTmpMonth: json['share_tmp_month'] as String?,
      shareQty: json['share_qty'] as int?,
      shareBrNo: json['share_br_no'] as String?,
      shareBrName: json['share_br_name'] as String?,
    );
  }
}

class RecentActivityListResponse {
  final List<RecentActivityItem> items;
  const RecentActivityListResponse({required this.items});

  factory RecentActivityListResponse.fromJson(Map<String, dynamic> json) {
    return RecentActivityListResponse(
      items: (json['items'] as List)
          .map((e) => RecentActivityItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
