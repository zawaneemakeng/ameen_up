/// สำหรับ POST /shares/history (step_up_token) — year เป็น ค.ศ. เสมอ ห้ามบวก 543 (default = DateTime.now().year)
class ShareHistoryRequest {
  final int year;
  const ShareHistoryRequest({required this.year});

  Map<String, dynamic> toJson() => {'year': year};
}

class SharePaymentItem {
  final String slipNo;
  final String tmpYear;
  final String tmpMonth;
  final int? tmpShareQty;
  final double? tmpShareBht;
  final DateTime? tmpDateRec;
  final double? shrSumBth;

  /// สาขาที่บันทึกรายการ — brName เป็น null ได้ถ้าไม่มีสาขานั้นในตาราง reference
  final String brNo;
  final String? brName;

  const SharePaymentItem({
    required this.slipNo,
    required this.tmpYear,
    required this.tmpMonth,
    this.tmpShareQty,
    this.tmpShareBht,
    this.tmpDateRec,
    this.shrSumBth,
    this.brNo = '',
    this.brName,
  });

  factory SharePaymentItem.fromJson(Map<String, dynamic> json) {
    return SharePaymentItem(
      slipNo: json['slip_no'] as String,
      tmpYear: json['tmp_year'] as String,
      tmpMonth: json['tmp_month'] as String,
      tmpShareQty: json['tmp_share_qty'] as int?,
      tmpShareBht: (json['tmp_share_bht'] as num?)?.toDouble(),
      tmpDateRec: json['tmp_date_rec'] != null
          ? DateTime.parse(json['tmp_date_rec'] as String)
          : null,
      shrSumBth: (json['shr_sum_bth'] as num?)?.toDouble(),
      brNo: json['br_no'] as String? ?? '',
      brName: json['br_name'] as String?,
    );
  }
}

class ShareHistoryListResponse {
  final int year;
  final List<SharePaymentItem> items;
  const ShareHistoryListResponse({required this.year, required this.items});

  factory ShareHistoryListResponse.fromJson(Map<String, dynamic> json) {
    return ShareHistoryListResponse(
      year: json['year'] as int,
      items: (json['items'] as List)
          .map((e) => SharePaymentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
