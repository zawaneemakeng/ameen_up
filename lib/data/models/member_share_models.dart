import 'package:ameenx/core/utils/account_no_format.dart';
import 'package:ameenx/data/models/guarantee_models.dart';

/// สำหรับ POST /shares/me (step_up_token — ต้องผ่าน PIN ก่อนเสมอ เพราะมีข้อมูลการเงิน)
class MemberShareItem {
  /// เลขที่หุ้น 10 หลัก (br_no+shr_no+mem_id รวมกัน — ไม่ใช่ ACCOUNT_NO)
  final String shareNo;
  final int? shrSumQty; // จำนวนหุ้นทั้งหมด
  final double? shrSumBth; // มูลค่าหุ้นรวม (บาท)

  // field อื่นๆ ในตารางจริงยังไม่ map เพราะความหมายกำกวม/เป็น field ภายในระบบหลัก
  final int? shrQty; // จำนวนหุ้นงวดปัจจุบัน
  final double? shrBth; // มูลค่าหุ้นงวดปัจจุบัน (บาท)
  final double? outstanding; // ยอดค้างชำระ
  final double? shrBthNopay; // มูลค่าหุ้นที่ยังไม่ชำระ
  final int? shrSumShrPrvyear; // จำนวนหุ้นสะสมปีก่อน
  final double? shrSumBthOld; // มูลค่าหุ้นสะสมปีก่อน (บาท)
  final DateTime? shrEndDate; // วันที่ปิดบัญชีหุ้น (null = ยังไม่ปิด)
  final DateTime? recDate; // วันที่ทำรายการล่าสุด

  const MemberShareItem({
    required this.shareNo,
    this.shrSumQty,
    this.shrSumBth,
    this.shrQty,
    this.shrBth,
    this.outstanding,
    this.shrBthNopay,
    this.shrSumShrPrvyear,
    this.shrSumBthOld,
    this.shrEndDate,
    this.recDate,
  });

  /// "0010101242" -> "001-01-01242" (ดู ShareNoFormat สำหรับที่มาของการแบ่งก้อน)
  String get shareNoFormatted => ShareNoFormat.format(shareNo);

  factory MemberShareItem.fromJson(Map<String, dynamic> json) {
    return MemberShareItem(
      shareNo: json['share_no'] as String,
      shrSumQty: json['shr_sum_qty'] as int?,
      shrSumBth: (json['shr_sum_bth'] as num?)?.toDouble(),
      shrQty: json['shr_qty'] as int?,
      shrBth: (json['shr_bth'] as num?)?.toDouble(),
      outstanding: (json['outstanding'] as num?)?.toDouble(),
      shrBthNopay: (json['shr_bth_nopay'] as num?)?.toDouble(),
      shrSumShrPrvyear: json['shr_sum_shr_prvyear'] as int?,
      shrSumBthOld: (json['shr_sum_bth_old'] as num?)?.toDouble(),
      shrEndDate: json['shr_end_date'] != null
          ? DateTime.parse(json['shr_end_date'] as String)
          : null,
      recDate: json['rec_date'] != null
          ? DateTime.parse(json['rec_date'] as String)
          : null,
    );
  }
}

class MemberShareListResponse {
  /// ชื่อเจ้าของหุ้นพร้อมคำนำหน้า — อยู่ระดับ list เพราะทุกใบเป็นของคนเดียวกัน
  /// backend ส่งมากับ /shares/me เลย แอปจึงไม่ต้องยิง /member/me ซ้ำแค่เพื่อเอาชื่อ
  final String? memberName;
  final List<MemberShareItem> items;

  /// หุ้นที่ติดค้ำสัญญาที่ยังไม่ปิดของฉัน แยกตามสัญญา
  final List<GuaranteeHold> guaranteeHolds;

  const MemberShareListResponse({
    this.memberName,
    required this.items,
    this.guaranteeHolds = const [],
  });

  factory MemberShareListResponse.fromJson(Map<String, dynamic> json) {
    return MemberShareListResponse(
      memberName: json['member_name'] as String?,
      items: (json['items'] as List)
          .map((e) => MemberShareItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      guaranteeHolds: parseGuaranteeList(
        json['guarantee_holds'],
        GuaranteeHold.fromJson,
      ),
    );
  }
}
