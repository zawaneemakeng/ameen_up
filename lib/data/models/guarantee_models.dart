/// ข้อมูลค้ำประกัน — ใช้ร่วมกันหลายหน้า
///   /loans/detail       -> LoanCollateral (หลักประกันครบชุดของสัญญา)
///   /accounts/me        -> GuaranteeHold ต่อบัญชี (ยอดเงินฝากติดค้ำ)
///   /shares/me          -> GuaranteeHold (หุ้นติดค้ำ)
///   /member/me/detail   -> GuaranteeingLoan (สัญญาของคนอื่นที่ฉันค้ำ)
/// server เก่า/ฐานที่ยังไม่มีตาราง loan_t_* จะไม่มี key -> ได้ลิสต์ว่าง
library;

List<T> parseGuaranteeList<T>(
  Object? raw,
  T Function(Map<String, dynamic>) fromJson,
) => (raw as List<dynamic>? ?? const [])
    .map((e) => fromJson(e as Map<String, dynamic>))
    .toList();

double? _num(Object? v) => (v as num?)?.toDouble();

/// ค้ำบุคคล (loan_t_guar)
class GuarantorPerson {
  final String? name;
  final String? memId;
  final double? amount; // วงเงินที่ค้ำ
  const GuarantorPerson({this.name, this.memId, this.amount});

  factory GuarantorPerson.fromJson(Map<String, dynamic> json) =>
      GuarantorPerson(
        name: json['name'] as String?,
        memId: json['mem_id'] as String?,
        amount: _num(json['amount']),
      );
}

/// ค้ำด้วยเงินฝาก (loan_t_saving)
class SavingCollateral {
  final String? accNo;
  final double? amount; // ยอดที่อายัดไว้
  const SavingCollateral({this.accNo, this.amount});

  factory SavingCollateral.fromJson(Map<String, dynamic> json) =>
      SavingCollateral(
        accNo: json['acc_no'] as String?,
        amount: _num(json['amount']),
      );
}

/// ค้ำด้วยหุ้น (loan_t_shr)
class ShareCollateral {
  final double? amount;
  const ShareCollateral({this.amount});

  factory ShareCollateral.fromJson(Map<String, dynamic> json) =>
      ShareCollateral(amount: _num(json['amount']));
}

/// ค้ำด้วยโฉนด (loan_t_deed)
class DeedCollateral {
  final String? deedNo;
  final String? location; // "ต.xx อ.xx จ.xx"
  final String? area; // "1-2-50 ไร่"
  final double? amount;
  const DeedCollateral({this.deedNo, this.location, this.area, this.amount});

  factory DeedCollateral.fromJson(Map<String, dynamic> json) => DeedCollateral(
    deedNo: json['deed_no'] as String?,
    location: json['location'] as String?,
    area: json['area'] as String?,
    amount: _num(json['amount']),
  );
}

/// หลักประกันครบชุดของสัญญาเดียว
class LoanCollateral {
  final List<GuarantorPerson> guarantors;
  final List<SavingCollateral> savings;
  final List<ShareCollateral> shares;
  final List<DeedCollateral> deeds;

  const LoanCollateral({
    this.guarantors = const [],
    this.savings = const [],
    this.shares = const [],
    this.deeds = const [],
  });

  bool get isEmpty =>
      guarantors.isEmpty && savings.isEmpty && shares.isEmpty && deeds.isEmpty;

  factory LoanCollateral.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LoanCollateral();
    return LoanCollateral(
      guarantors: parseGuaranteeList(
        json['guarantors'],
        GuarantorPerson.fromJson,
      ),
      savings: parseGuaranteeList(json['savings'], SavingCollateral.fromJson),
      shares: parseGuaranteeList(json['shares'], ShareCollateral.fromJson),
      deeds: parseGuaranteeList(json['deeds'], DeedCollateral.fromJson),
    );
  }
}

/// ยอดที่ติดค้ำสัญญาหนึ่ง (เงินฝาก/หุ้น)
class GuaranteeHold {
  final String lcontId;
  final double? amount;
  const GuaranteeHold({required this.lcontId, this.amount});

  factory GuaranteeHold.fromJson(Map<String, dynamic> json) => GuaranteeHold(
    lcontId: json['lcont_id'] as String,
    amount: _num(json['amount']),
  );
}

/// สัญญาของคนอื่นที่ฉันค้ำ
class GuaranteeingLoan {
  final String lcontId;
  final String? borrowerName;
  final double? amount; // วงเงินที่ฉันค้ำ
  final double? loanBalance; // หนี้คงเหลือของสัญญานั้น
  const GuaranteeingLoan({
    required this.lcontId,
    this.borrowerName,
    this.amount,
    this.loanBalance,
  });

  factory GuaranteeingLoan.fromJson(Map<String, dynamic> json) =>
      GuaranteeingLoan(
        lcontId: json['lcont_id'] as String,
        borrowerName: json['borrower_name'] as String?,
        amount: _num(json['amount']),
        loanBalance: _num(json['loan_balance']),
      );
}
