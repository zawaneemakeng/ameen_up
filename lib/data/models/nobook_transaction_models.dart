/// POST /accounts/history (step_up_token) — year เป็น ค.ศ. เสมอ, UI จำกัดแค่ ม.ค.-เดือนปัจจุบัน
class AccountHistoryRequest {
  final String accountNo;
  final int year;
  final int month;
  const AccountHistoryRequest({
    required this.accountNo,
    required this.year,
    required this.month,
  });

  Map<String, dynamic> toJson() => {
    'account_no': accountNo,
    'year': year,
    'month': month,
  };
}

class AccountTransactionItem {
  final DateTime? currDate;
  final double? depCash;
  final double? wdlCash;
  final double? nBalance;
  final String? nobookCause;

  // isDeposit ตัดสินจาก F_TRANS_TYPE 'R'/'P' ฝั่ง backend โดยตรง ไม่ต้องเดาจาก dep_cash > 0
  final bool isDeposit;
  // label = คำอธิบายธุรกรรมจาก backend (fallback ไป nobook_cause แล้วค่อย "ฝากเงิน"/"ถอนเงิน")
  final String label;

  const AccountTransactionItem({
    this.currDate,
    this.depCash,
    this.wdlCash,
    this.nBalance,
    this.nobookCause,
    required this.isDeposit,
    required this.label,
  });

  factory AccountTransactionItem.fromJson(Map<String, dynamic> json) {
    return AccountTransactionItem(
      currDate: json['curr_date'] != null
          ? DateTime.parse(json['curr_date'] as String)
          : null,
      depCash: (json['dep_cash'] as num?)?.toDouble(),
      wdlCash: (json['wdl_cash'] as num?)?.toDouble(),
      nBalance: (json['n_balance'] as num?)?.toDouble(),
      nobookCause: json['nobook_cause'] as String?,
      isDeposit: json['is_deposit'] as bool,
      label: json['label'] as String,
    );
  }

  /// ยอดที่ควรโชว์เป็นตัวเลขหลัก (ฝากบวก ถอนลบ) เอาไว้แสดงในการ์ดแบบรวมช่องเดียว
  double get amount {
    if (isDeposit) return depCash ?? 0;
    return -(wdlCash ?? 0);
  }
}

class AccountHistoryListResponse {
  final String accountNo;
  final int year;
  final int month;
  final List<AccountTransactionItem> items;

  const AccountHistoryListResponse({
    required this.accountNo,
    required this.year,
    required this.month,
    required this.items,
  });

  factory AccountHistoryListResponse.fromJson(Map<String, dynamic> json) {
    return AccountHistoryListResponse(
      accountNo: json['account_no'] as String,
      year: json['year'] as int,
      month: json['month'] as int,
      items: (json['items'] as List)
          .map(
            (e) => AccountTransactionItem.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

/// POST /accounts/statement และ /accounts/statement/pdf — ช่วงสูงสุด 12 เดือน (backend บังคับซ้ำอีกชั้น)
class AccountStatementRequest {
  final String accountNo;
  final int fromYear;
  final int fromMonth;
  final int toYear;
  final int toMonth;

  const AccountStatementRequest({
    required this.accountNo,
    required this.fromYear,
    required this.fromMonth,
    required this.toYear,
    required this.toMonth,
  });

  Map<String, dynamic> toJson() => {
    'account_no': accountNo,
    'from_year': fromYear,
    'from_month': fromMonth,
    'to_year': toYear,
    'to_month': toMonth,
  };
}

/// 1 บรรทัดในตาราง statement — backend แยก date/time มาให้แล้ว ไม่ต้อง parse เอง
class StatementTransaction {
  final String date; // YYYY-MM-DD
  final String time; // HH:MM:SS
  final String label;
  final double deposit;
  final double withdraw;
  final double? balance;

  const StatementTransaction({
    required this.date,
    required this.time,
    required this.label,
    required this.deposit,
    required this.withdraw,
    this.balance,
  });

  factory StatementTransaction.fromJson(Map<String, dynamic> json) =>
      StatementTransaction(
        date: json['date'] as String,
        time: json['time'] as String,
        label: json['label'] as String,
        deposit: (json['deposit'] as num).toDouble(),
        withdraw: (json['withdraw'] as num).toDouble(),
        balance: (json['balance'] as num?)?.toDouble(),
      );
}

/// ⚠️ ยอดรวมมาจาก backend ห้ามบวกเองในแอป — ไม่งั้นเลขบนจอจะไม่ตรงกับ PDF ที่ backend สร้าง
class AccountStatementData {
  final String accountNo;
  final String? accountName;
  final String? accTypeDesc;
  final String? memberName;

  final int fromYear;
  final int fromMonth;
  final int toYear;
  final int toMonth;

  final int depositCount;
  final double depositTotal;
  final int withdrawCount;
  final double withdrawTotal;

  final List<StatementTransaction> items;

  const AccountStatementData({
    required this.accountNo,
    this.accountName,
    this.accTypeDesc,
    this.memberName,
    required this.fromYear,
    required this.fromMonth,
    required this.toYear,
    required this.toMonth,
    required this.depositCount,
    required this.depositTotal,
    required this.withdrawCount,
    required this.withdrawTotal,
    required this.items,
  });

  factory AccountStatementData.fromJson(Map<String, dynamic> json) =>
      AccountStatementData(
        accountNo: json['account_no'] as String,
        accountName: json['account_name'] as String?,
        accTypeDesc: json['acc_type_desc'] as String?,
        memberName: json['member_name'] as String?,
        fromYear: json['from_year'] as int,
        fromMonth: json['from_month'] as int,
        toYear: json['to_year'] as int,
        toMonth: json['to_month'] as int,
        depositCount: json['deposit_count'] as int,
        depositTotal: (json['deposit_total'] as num).toDouble(),
        withdrawCount: json['withdraw_count'] as int,
        withdrawTotal: (json['withdraw_total'] as num).toDouble(),
        items: ((json['items'] as List?) ?? const [])
            .map((e) => StatementTransaction.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

/// ไฟล์ PDF ที่ backend สร้างให้ — ส่งมาเป็น base64 ในซองที่เข้ารหัสแล้ว
class StatementPdfData {
  final String filename;
  final String pdfBase64;

  const StatementPdfData({required this.filename, required this.pdfBase64});

  factory StatementPdfData.fromJson(Map<String, dynamic> json) =>
      StatementPdfData(
        filename: json['filename'] as String,
        pdfBase64: json['pdf_base64'] as String,
      );
}
