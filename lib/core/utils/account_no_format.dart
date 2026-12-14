// จัดรูปเลขที่บัญชีตามที่พิมพ์บนเอกสาร/หน้าสมุด
//
// ⚠️ ไม่ใช่ตัวปิดเลข (ดู MaskUtil) — โชว์ครบทุกหลัก ใช้ได้เฉพาะจอที่ผ่าน step-up PIN
// ⚠️ ขีดตามความหมายของเลข ไม่ใช่ทุก 3 หลัก จึงผูกกับความยาวเป๊ะๆ ไม่ตรงก็ไม่ขีด

/// ตัดเป็นก้อนตาม [groups] คั่นด้วย '-' — ความยาวไม่เท่าผลรวมของ groups คืน null
///
/// ⚠️ คืน null ไม่ใช่ค่าเดิม เพราะค่าที่ขีดมาแล้วจะเท่ากับค่าเดิมเป๊ะ ผู้เรียกที่เช็ก
/// `ผลลัพธ์ == ค่าเดิม` จะเข้าใจผิดว่าขีดไม่สำเร็จ
String? _groupedOrNull(String value, List<int> groups) {
  final digits = value.replaceAll(RegExp(r'\D'), '');
  if (digits.length != groups.reduce((a, b) => a + b)) return null;

  final parts = <String>[];
  var start = 0;
  for (final size in groups) {
    parts.add(digits.substring(start, start + size));
    start += size;
  }

  return parts.join('-');
}

/// เลขที่บัญชีเงินฝาก 11 หลัก (account_no) — "33333333335" -> "333-33-33333-5"
class AccountNoFormat {
  static const List<int> _groups = [3, 2, 5, 1];

  static String format(String value) =>
      _groupedOrNull(value, _groups) ?? value;
}

/// เลขที่บัญชีหุ้น 10 หลัก — "0010101242" -> "001-01-01242"
/// แบ่งเป็น สาขา(3) - เล่มหุ้น(2) - เลขสมาชิก(5) ตาม br_no+shr_no+mem_id
class ShareNoFormat {
  static const List<int> _groups = [3, 2, 5];

  static String format(String value) => formatOrNull(value) ?? value;

  /// null = ความยาวไม่ใช่ 10 หลัก ขีดให้ไม่ได้ — ผู้เรียกเลือก fallback เองได้
  static String? formatOrNull(String value) =>
      _groupedOrNull(value, _groups);
}
