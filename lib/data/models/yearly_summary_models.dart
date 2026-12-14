/// สำหรับ POST /home/yearly-summary (step_up_token) — กรองด้วย year+month คู่กัน, year เป็น ค.ศ. เสมอ (ห้ามบวก 543)
class YearlySummaryRequest {
  final int year;
  final int month;
  const YearlySummaryRequest({required this.year, required this.month});

  Map<String, dynamic> toJson() => {'year': year, 'month': month};
}

class YearlySummaryResponse {
  final int year;
  final int month;
  final double accountDeposit;
  final double accountWithdraw;
  final double loanPaid;
  final double sharePaid;
  final double totalIn;
  final double totalOut;

  const YearlySummaryResponse({
    required this.year,
    required this.month,
    required this.accountDeposit,
    required this.accountWithdraw,
    required this.loanPaid,
    required this.sharePaid,
    required this.totalIn,
    required this.totalOut,
  });

  factory YearlySummaryResponse.fromJson(Map<String, dynamic> json) {
    return YearlySummaryResponse(
      year: json['year'] as int,
      month: json['month'] as int,
      accountDeposit: (json['account_deposit'] as num).toDouble(),
      accountWithdraw: (json['account_withdraw'] as num).toDouble(),
      loanPaid: (json['loan_paid'] as num).toDouble(),
      sharePaid: (json['share_paid'] as num).toDouble(),
      totalIn: (json['total_in'] as num).toDouble(),
      totalOut: (json['total_out'] as num).toDouble(),
    );
  }
}
