import 'package:ameenx/data/models/guarantee_models.dart';

/// สำหรับ POST /loans/detail (step_up_token — ต้องผ่าน PIN ก่อนเสมอ)
class LoanDetailRequest {
  final String lcontId;
  const LoanDetailRequest({required this.lcontId});

  Map<String, dynamic> toJson() => {'lcont_id': lcontId};
}

class LoanDetailItem {
  final String lcontId;
  final String? lsubName; // ชื่อประเภทสินเชื่อ เช่น "สินเชื่อรถยนต์"

  // ใช้ reccode จับคู่รูป asset ตาม loan_type_assets.dart (ไม่ใช่ lsub_code/l_type_code)
  final String?
  reccode; // เช่น "ฉ.", "ส.", "พ.", "ค.", "ช1.", "ช2.", "ช3.", "ช4."

  final DateTime? lcontDate; // วันเริ่มสัญญา
  final DateTime? lcontEndDate; // วันสิ้นสุดสัญญา
  final DateTime? lnextDate; // กำหนดชำระครั้งถัดไป

  final double? lcontApproveSal; // เงินต้น
  final double? lcontInterest; // อัตรากำไร (% ต่อปี)
  final double? lcontSal; // ค่างวดต่อเดือน
  final double? lcontAmountSal; // ยอดคงเหลือ

  final int? lcontMaxInstall; // จำนวนงวดทั้งหมด
  final int paidInstallments; // จำนวนงวดที่จ่ายไปแล้ว
  final double? percentPaid; // % ที่จ่ายไปแล้ว
  final DateTime? lastPaymentDate; // วันที่ชำระล่าสุด — แทนที่กราฟรายเดือนเดิม
  final LoanCollateral collateral; // หลักประกัน (ผู้ค้ำ/เงินฝาก/หุ้น/โฉนด)

  const LoanDetailItem({
    required this.lcontId,
    this.lsubName,
    this.reccode,
    this.lcontDate,
    this.lcontEndDate,
    this.lnextDate,
    this.lcontApproveSal,
    this.lcontInterest,
    this.lcontSal,
    this.lcontAmountSal,
    this.lcontMaxInstall,
    required this.paidInstallments,
    this.percentPaid,
    this.lastPaymentDate,
    this.collateral = const LoanCollateral(),
  });

  factory LoanDetailItem.fromJson(Map<String, dynamic> json) {
    return LoanDetailItem(
      lcontId: json['lcont_id'] as String,
      lsubName: json['lsub_name'] as String?,
      reccode: json['reccode'] as String?,
      lcontDate: json['lcont_date'] != null
          ? DateTime.parse(json['lcont_date'] as String)
          : null,
      lcontEndDate: json['lcont_end_date'] != null
          ? DateTime.parse(json['lcont_end_date'] as String)
          : null,
      lnextDate: json['lnext_date'] != null
          ? DateTime.parse(json['lnext_date'] as String)
          : null,
      lcontApproveSal: (json['lcont_approve_sal'] as num?)?.toDouble(),
      lcontInterest: (json['lcont_interest'] as num?)?.toDouble(),
      lcontSal: (json['lcont_sal'] as num?)?.toDouble(),
      lcontAmountSal: (json['lcont_amount_sal'] as num?)?.toDouble(),
      lcontMaxInstall: json['lcont_max_install'] as int?,
      paidInstallments: json['paid_installments'] as int,
      percentPaid: (json['percent_paid'] as num?)?.toDouble(),
      lastPaymentDate: json['last_payment_date'] != null
          ? DateTime.parse(json['last_payment_date'] as String)
          : null,
      collateral: LoanCollateral.fromJson(
        json['collateral'] as Map<String, dynamic>?,
      ),
    );
  }
}
