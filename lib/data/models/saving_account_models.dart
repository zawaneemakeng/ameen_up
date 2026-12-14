import 'package:ameenx/data/models/guarantee_models.dart';

/// สำหรับ POST /accounts/me (step_up_token) มี balance/available เป็นข้อมูลการเงิน (เหมือน MemberDetailResponse)
class SavingAccountItem {
  final String accountNo;
  final String accType;
  final String? accTypeDesc; // join มาจาก bk_m_acc_type ฝั่ง server
  final String? accountName;
  final double? balance;
  final double? available;
  final DateTime? openDate;
  final String? accStatus;
  final List<GuaranteeHold>
  guaranteeHolds; // ยอดที่บัญชีนี้ติดค้ำสัญญาที่ยังไม่ปิด
  final String branch; // TODO: รอ backend ส่งสาขาจริงมา ตอนนี้ mock ไว้ก่อน

  const SavingAccountItem({
    required this.accountNo,
    required this.accType,
    this.accTypeDesc,
    this.accountName,
    this.balance,
    this.available,
    this.openDate,
    this.accStatus,
    this.guaranteeHolds = const [],
    this.branch = 'สำนักงานใหญ่',
  });

  factory SavingAccountItem.fromJson(Map<String, dynamic> json) {
    return SavingAccountItem(
      accountNo: json['account_no'] as String,
      accType: json['acc_type'] as String,
      accTypeDesc: json['acc_type_desc'] as String?,
      accountName: json['account_name'] as String?,
      balance: (json['balance'] as num?)?.toDouble(),
      available: (json['available'] as num?)?.toDouble(),
      openDate: json['open_date'] != null
          ? DateTime.parse(json['open_date'] as String)
          : null,
      accStatus: json['acc_status'] as String?,
      guaranteeHolds: parseGuaranteeList(
        json['guarantee_holds'],
        GuaranteeHold.fromJson,
      ),
      // ⚠️ backend ยังไม่ส่ง 'branch' มา — ใช้ mock ไปก่อนถ้าไม่มี key นี้ใน json
      branch: json['branch'] as String? ?? 'สำนักงานใหญ่',
    );
  }
}

class SavingAccountListResponse {
  final List<SavingAccountItem> items;
  const SavingAccountListResponse({required this.items});

  factory SavingAccountListResponse.fromJson(Map<String, dynamic> json) {
    return SavingAccountListResponse(
      items: (json['items'] as List)
          .map((e) => SavingAccountItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
