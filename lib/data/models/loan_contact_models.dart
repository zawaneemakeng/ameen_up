/// สำหรับ POST /loans/me (step_up_token — ต้องผ่าน PIN ก่อนเสมอ เพราะมีข้อมูลการเงิน)
class LoanContactItem {
  final String lcontId;
  final String? lsubName; // ชื่อประเภทสินเชื่อ เช่น "สินเชื่อรถยนต์"
  final String?
  reccode; // code สั้นๆ ประเภทสินเชื่อ — ใช้จับคู่รูป asset (ดู loan_type_assets.dart)
  final DateTime? lcontDate;

  /// ⚠️ ยอดผ่อนต่อเดือน — ไม่ใช่เงินต้น (แก้ความหมายแล้ว ยืนยันจากเจ้าของระบบหลัก)
  final double? lcontSal;

  /// จำนวนเงินที่ขออนุมัติ (เงินต้น) — field ที่ถูกต้องสำหรับ "เงินต้น"
  final double? lcontApproveSal;

  final double? lcontEndsal; // ยอดคงเหลือ
  final double?
  lcontInterest; // อัตรากำไร (%) — ห้ามเรียก "ดอกเบี้ย" (แอปสหกรณ์อิสลาม)

  /// จำนวนงวดทั้งหมด — ใช้ LCONT_MAX_INSTALL ไม่ใช่ lcontNumInst
  final int? lcontMaxInstall;

  final DateTime? lnextDate; // วันครบกำหนดงวดถัดไป
  final String? lcontStatusFlag; // สถานะสัญญา (ยังไม่ยืนยันความหมายแต่ละค่า)

  const LoanContactItem({
    required this.lcontId,
    this.lsubName,
    this.reccode,
    this.lcontDate,
    this.lcontSal,
    this.lcontApproveSal,
    this.lcontEndsal,
    this.lcontInterest,
    this.lcontMaxInstall,
    this.lnextDate,
    this.lcontStatusFlag,
  });

  factory LoanContactItem.fromJson(Map<String, dynamic> json) {
    return LoanContactItem(
      lcontId: json['lcont_id'] as String,
      lsubName: json['lsub_name'] as String?,
      reccode: json['reccode'] as String?,
      lcontDate: json['lcont_date'] != null
          ? DateTime.parse(json['lcont_date'] as String)
          : null,
      lcontSal: (json['lcont_sal'] as num?)?.toDouble(),
      lcontApproveSal: (json['lcont_approve_sal'] as num?)?.toDouble(),
      lcontEndsal: (json['lcont_endsal'] as num?)?.toDouble(),
      lcontInterest: (json['lcont_interest'] as num?)?.toDouble(),
      lcontMaxInstall: json['lcont_max_install'] as int?,
      lnextDate: json['lnext_date'] != null
          ? DateTime.parse(json['lnext_date'] as String)
          : null,
      lcontStatusFlag: json['lcont_status_flag'] as String?,
    );
  }
}

class LoanContactListResponse {
  final List<LoanContactItem> items;
  const LoanContactListResponse({required this.items});

  factory LoanContactListResponse.fromJson(Map<String, dynamic> json) {
    return LoanContactListResponse(
      items: (json['items'] as List)
          .map((e) => LoanContactItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
