/// จับคู่ RECCODE (จากตาราง loan_m_sub_name) กับ path รูป asset ในเครื่อง
const Map<String, String> loanTypeAssetPaths = {
  'ฉ.':
      'assets/loan_types/emergency.png', // ฉุกเฉิน (ปกติ/พิเศษ ใช้รูปเดียวกัน)
  'ส.': 'assets/loan_types/emergency.png', // สามัญ (ปกติ)
  'พ.': 'assets/loan_types/special.png', // พิเศษ
  'ค.': 'assets/loan_types/special.png', // พิเศษ (โครงการ)
  'ช1.': 'assets/loan_types/goods.png', // สินค้าทั่วไป
  'ช2.': 'assets/loan_types/motorcycle.png', // รถจักรยานยนต์
  'ช3.': 'assets/loan_types/car.png', // รถยนต์
  'ช4.': 'assets/loan_types/land.png', // ที่ดิน
};

/// รูป fallback ตอนหา code ไม่เจอ หรือ reccode เป็น null
///
/// ⚠️ ไฟล์นี้ยังไม่มีจริงใน assets/loan_types/ ทุกที่จึงตกไปที่ errorBuilder ของ
/// Image.asset (ไอคอนกระเป๋าเงิน) อยากได้รูปจริงต้องเพิ่มไฟล์เอง
const String loanTypeFallbackAsset = 'assets/loan_types/default.png';

/// เทียบหลวมๆ — reccode เป็น bpchar(3) บางแถวมีช่องว่างต่อท้าย และบางที่ไม่มีจุด
/// (เช่น "ช3" แทน "ช3.") ซึ่งควรได้รูปเดียวกัน
String _normalize(String reccode) => reccode.trim().replaceAll('.', '');

final Map<String, String> _normalizedAssetPaths = {
  for (final entry in loanTypeAssetPaths.entries)
    _normalize(entry.key): entry.value,
};

/// คืน path รูป asset ที่ตรงกับ code นี้ — คืน [loanTypeFallbackAsset] ถ้าไม่รู้จัก
String loanTypeAssetPathFor(String? reccode) {
  if (reccode == null) return loanTypeFallbackAsset;
  return loanTypeAssetPaths[reccode] ??
      _normalizedAssetPaths[_normalize(reccode)] ??
      loanTypeFallbackAsset;
}
