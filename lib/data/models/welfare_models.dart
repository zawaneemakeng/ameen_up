/// สำหรับ POST /welfare/history (step_up_token) — year เป็น ค.ศ. เสมอ (server กรองจาก REC_DATE)
class WelfareHistoryRequest {
  final int year;
  const WelfareHistoryRequest({required this.year});

  Map<String, dynamic> toJson() => {'year': year};
}

class WelfareItem {
  final int seqNo;
  final DateTime? recDate; // วันที่บันทึกรายการ
  final String? detail; // รายละเอียดการใช้สวัสดิการ
  final double? amount; // จำนวนเงิน

  const WelfareItem({required this.seqNo, this.recDate, this.detail, this.amount});

  factory WelfareItem.fromJson(Map<String, dynamic> json) {
    return WelfareItem(
      seqNo: json['seq_no'] as int,
      recDate: json['rec_date'] != null
          ? DateTime.parse(json['rec_date'] as String)
          : null,
      detail: json['wfin_detail'] as String?,
      amount: (json['wfin_amount'] as num?)?.toDouble(),
    );
  }
}

class WelfareHistoryListResponse {
  final int year;
  final List<WelfareItem> items;

  const WelfareHistoryListResponse({required this.year, required this.items});

  factory WelfareHistoryListResponse.fromJson(Map<String, dynamic> json) {
    return WelfareHistoryListResponse(
      year: json['year'] as int,
      items: (json['items'] as List)
          .map((e) => WelfareItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
