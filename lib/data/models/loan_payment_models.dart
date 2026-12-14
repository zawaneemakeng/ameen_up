/// สำหรับ POST /loans/history (step_up_token) — year เป็น ค.ศ. เสมอ กรองตาม "ปี" อย่างเดียว
class LoanHistoryRequest {
  final String lcontId;
  final int year;
  const LoanHistoryRequest({required this.lcontId, required this.year});

  Map<String, dynamic> toJson() => {'lcont_id': lcontId, 'year': year};
}

class LoanPaymentItem {
  final DateTime? lpdDate; // เวลา
  final double? sumSal; // จำนวนเงิน
  final String? remark; // โนต

  // ---- ใช้เฉพาะหน้าใบเสร็จอย่างย่อ หน้าประวัติไม่โชว์ ----
  final String? lregRecno; // เลขที่ใบเสร็จของระบบหลัก
  final double? lpdSal; // ส่วนที่ตัดเงินต้น
  final double? lpdInte; // ส่วนที่ตัดกำไร
  final double? lcontBalAmount; // ยอดคงเหลือหลังงวดนี้
  final String? brNo;
  final String? brName;

  const LoanPaymentItem({
    this.lpdDate,
    this.sumSal,
    this.remark,
    this.lregRecno,
    this.lpdSal,
    this.lpdInte,
    this.lcontBalAmount,
    this.brNo,
    this.brName,
  });

  factory LoanPaymentItem.fromJson(Map<String, dynamic> json) {
    return LoanPaymentItem(
      lpdDate: json['lpd_date'] != null
          ? DateTime.parse(json['lpd_date'] as String)
          : null,
      sumSal: (json['sum_sal'] as num?)?.toDouble(),
      remark: json['remark'] as String?,
      lregRecno: json['lreg_recno'] as String?,
      lpdSal: (json['lpd_sal'] as num?)?.toDouble(),
      lpdInte: (json['lpd_inte'] as num?)?.toDouble(),
      lcontBalAmount: (json['lcont_bal_amount'] as num?)?.toDouble(),
      brNo: json['br_no'] as String?,
      brName: json['br_name'] as String?,
    );
  }
}

class LoanHistoryListResponse {
  final String lcontId;
  final int year;
  final List<LoanPaymentItem> items;

  const LoanHistoryListResponse({
    required this.lcontId,
    required this.year,
    required this.items,
  });

  factory LoanHistoryListResponse.fromJson(Map<String, dynamic> json) {
    return LoanHistoryListResponse(
      lcontId: json['lcont_id'] as String,
      year: json['year'] as int,
      items: (json['items'] as List)
          .map((e) => LoanPaymentItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
