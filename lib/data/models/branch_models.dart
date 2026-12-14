class BranchItem {
  final String brNo;
  final String? brName;
  final String? brAddr;
  final String? districtName;
  final String? provinceName;
  final String? brZipcode;
  final String? brTelno;
  final String? brFaxno;

  const BranchItem({
    required this.brNo,
    this.brName,
    this.brAddr,
    this.districtName,
    this.provinceName,
    this.brZipcode,
    this.brTelno,
    this.brFaxno,
  });

  /// รวมที่อยู่เต็มเป็นบรรทัดเดียว
  String get fullAddress {
    final parts = <String>[
      if (brAddr != null && brAddr!.isNotEmpty) brAddr!,
      if (districtName != null && districtName!.isNotEmpty)
        'อำเภอ$districtName',
      if (provinceName != null && provinceName!.isNotEmpty)
        'จังหวัด$provinceName',
      if (brZipcode != null && brZipcode!.isNotEmpty) brZipcode!,
    ];
    return parts.isEmpty ? '-' : parts.join(' ');
  }

  factory BranchItem.fromJson(Map<String, dynamic> json) {
    return BranchItem(
      brNo: json['br_no'] as String,
      brName: json['br_name'] as String?,
      brAddr: json['br_addr'] as String?,
      districtName: json['district_name'] as String?,
      provinceName: json['province_name'] as String?,
      brZipcode: json['br_zipcode'] as String?,
      brTelno: json['br_telno'] as String?,
      brFaxno: json['br_faxno'] as String?,
    );
  }
}

class BranchListResponse {
  final List<BranchItem> items;
  const BranchListResponse({required this.items});

  factory BranchListResponse.fromJson(Map<String, dynamic> json) {
    return BranchListResponse(
      items: (json['items'] as List)
          .map((e) => BranchItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
