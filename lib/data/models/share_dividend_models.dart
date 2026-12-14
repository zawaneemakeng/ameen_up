/// สำหรับ POST /shares/dividend (step_up_token) — [year] เป็น ค.ศ. optional, null = backend หาปีล่าสุดเอง (ห้าม default เป็น DateTime.now().year)
class ShareDividendRequest {
  final int? year;
  const ShareDividendRequest({this.year});

  Map<String, dynamic> toJson() => {if (year != null) 'year': year};
}

class ShareDividendData {
  final String shrYear;
  final double? shrSumupDiv;
  final double? shrRateDiv;

  const ShareDividendData({
    required this.shrYear,
    this.shrSumupDiv,
    this.shrRateDiv,
  });

  /// อ่าน response ของ POST /shares/dividends — {"items": [...]}
  /// ไม่มีข้อมูล = items ว่าง (ไม่ใช่ 404) เรียงจากปีล่าสุดมาแล้วจาก backend
  static List<ShareDividendData> listFromJson(Map<String, dynamic> json) =>
      ((json['items'] as List?) ?? const [])
          .map((e) => ShareDividendData.fromJson(e as Map<String, dynamic>))
          .toList();

  factory ShareDividendData.fromJson(Map<String, dynamic> json) {
    return ShareDividendData(
      shrYear: json['shr_year'] as String,
      shrSumupDiv: (json['shr_sumup_div'] as num?)?.toDouble(),
      shrRateDiv: (json['shr_rate_div'] as num?)?.toDouble(),
    );
  }
}
