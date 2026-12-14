import 'package:ameenx/data/models/guarantee_models.dart';

/// สำหรับ POST /member/me (access_token)
class MemberBasicResponse {
  final String memId;
  final String fname;
  final String lname;
  final String ptitleId;
  final String? ptitleName;
  final String? picture;

  const MemberBasicResponse({
    required this.memId,
    required this.fname,
    required this.lname,
    required this.ptitleId,
    this.ptitleName,
    this.picture,
  });

  factory MemberBasicResponse.fromJson(Map<String, dynamic> json) {
    return MemberBasicResponse(
      memId: json['mem_id'] as String,
      fname: json['fname'] as String,
      lname: json['lname'] as String,
      ptitleId: json['ptitle_id'] as String,
      // join มาจาก mem_m_ptitle ฝั่ง backend เช่น "นาย"/"นาง"/"นางสาว" (อาจเป็น null)
      ptitleName: json['ptitle_name'] as String?,
      picture: json['picture'] as String?,
    );
  }

  /// ใช้โชว์ที่ Welcome เช่น "สวัสดี คุณสมชาย ใจดี"
  String get fullName => '$fname $lname';

  /// ใช้โชว์ที่หน้าการตั้งค่า พร้อมคำนำหน้าชื่อจริง — fallback ไป fullName ถ้า ptitleName เป็น null
  String get fullNameWithTitle =>
      ptitleName != null ? '$ptitleName$fname $lname' : fullName;
}

/// สำหรับ POST /member/me/detail (step_up_token)
class MemberDetailResponse {
  final String memId;
  final String? idCard;
  final String? mobileTel;
  final String? houseTel;
  final String? address;
  final String? mooAddr;
  final String? tumbol;
  final String? tanon;
  final String? soi;
  final String? districtId;
  final String?
  districtName; // join มาจาก mem_m_district ฝั่ง server เช่น "เมืองสงขลา"
  final String? provinceId;
  final String?
  provinceName; // join มาจาก mem_m_province ฝั่ง server เช่น "สงขลา"
  final String? zipCode;
  final DateTime dmyBirth;
  final String? father;
  final String? mother;
  final String? bloGroup;
  final double? memComm;
  final int? memShrPer;
  final double? shrOld;
  final double? intCurYear;

  /// สัญญาของคนอื่นที่ฉันเป็นผู้ค้ำ
  final List<GuaranteeingLoan> guaranteeing;

  const MemberDetailResponse({
    required this.memId,
    this.idCard,
    this.mobileTel,
    this.houseTel,
    this.address,
    this.mooAddr,
    this.tumbol,
    this.tanon,
    this.soi,
    this.districtId,
    this.districtName,
    this.provinceId,
    this.provinceName,
    this.zipCode,
    required this.dmyBirth,
    this.father,
    this.mother,
    this.bloGroup,
    this.memComm,
    this.memShrPer,
    this.shrOld,
    this.intCurYear,
    this.guaranteeing = const [],
  });

  factory MemberDetailResponse.fromJson(Map<String, dynamic> json) {
    return MemberDetailResponse(
      memId: json['mem_id'] as String,
      idCard: json['id_card'] as String?,
      mobileTel: json['mobile_tel'] as String?,
      houseTel: json['house_tel'] as String?,
      address: json['address'] as String?,
      mooAddr: json['moo_addr'] as String?,
      tumbol: json['tumbol'] as String?,
      tanon: json['tanon'] as String?,
      soi: json['soi'] as String?,
      districtId: json['district_id'] as String?,
      districtName: json['district_name'] as String?,
      provinceId: json['province_id'] as String?,
      provinceName: json['province_name'] as String?,
      zipCode: json['zip_code'] as String?,
      dmyBirth: DateTime.parse(json['dmy_birth'] as String),
      father: json['father'] as String?,
      mother: json['mother'] as String?,
      bloGroup: json['blo_group'] as String?,
      memComm: (json['mem_comm'] as num?)?.toDouble(),
      memShrPer: json['mem_shr_per'] as int?,
      shrOld: (json['shr_old'] as num?)?.toDouble(),
      intCurYear: (json['int_cur_year'] as num?)?.toDouble(),
      guaranteeing: parseGuaranteeList(
        json['guaranteeing'],
        GuaranteeingLoan.fromJson,
      ),
    );
  }
}
