import 'package:ameenx/core/utils/account_no_format.dart';

class MaskUtil {
  static const int _maskCount = 3;

  static String accountNo(String value) => _maskTail(value);

  /// เลขที่สมาชิก 10 หลัก ปิด 3 ตัวท้าย — "0010101242" -> "001-01-01xxx"
  ///
  /// ต่อจาก ShareNoFormat (เลขเดียวกัน) ให้ตำแหน่งขีดตรงกับหน้าหุ้น/หน้า QR เสมอ
  ///
  /// ⚠️ ยังต้องปิดท้าย ต่างจากหน้าหุ้น/QR/ใบเสร็จที่โชว์เต็ม
  /// — ผู้เรียกหลักคือการ์ดโปรไฟล์ใน setting_page ที่ดึงจาก /member/me ซึ่งใช้แค่
  /// access_token ไม่ได้ผ่าน step-up PIN จึงไม่ควรโผล่เลขเต็ม
  /// (member_detail_page ผ่าน step-up แล้ว แต่ใช้ตัวนี้ด้วยเพื่อให้สองจอโชว์ตรงกัน)
  static String memberNo(String value) {
    // null = ไม่ใช่ 10 หลัก ขีด 3-2-5 ไม่ได้ ถอยไปปิดแบบ _maskTail
    final grouped = ShareNoFormat.formatOrNull(value);
    if (grouped == null) return _maskTail(value);

    return grouped.substring(0, grouped.length - _maskCount) + 'x' * _maskCount;
  }

  /// เลขบัญชีแบบเปิด — จัดกลุ่มละ 3 หลักเหมือนตอนปิด เช่น `000-123-456`
  static String accountNoFull(String value) => _groupBy3(value);

  /// ถ้ามีตัวอักษรปนมา (เลขบัญชีบางระบบไม่ใช่ตัวเลขล้วน) คืนค่าดิบไปเลย
  /// — จัดกลุ่มแล้วจะตัดตัวอักษรทิ้ง กลายเป็นคนละเลข
  static String _groupBy3(String value) {
    final digits = _digits(value);
    if (digits.length != value.trim().length) return value.trim();
    final groups = <String>[];
    for (var i = 0; i < digits.length; i += 3) {
      final end = (i + 3 < digits.length) ? i + 3 : digits.length;
      groups.add(digits.substring(i, end));
    }
    return groups.join('-');
  }

  /// เลขบัตรประชาชนแบบปิด — เหลือ 3 หลักท้าย เช่น `x-xxxx-xxxxx-67-8`
  static String idCard(String value) {
    final digits = _digits(value);
    if (digits.length <= 3) return 'x' * digits.length;
    final masked =
        'x' * (digits.length - 3) + digits.substring(digits.length - 3);
    return _groupIdCard(masked);
  }

  /// เลขบัตรประชาชนแบบเปิด — จัดกลุ่มตามหน้าบัตร เช่น `1-2345-67890-67-8`
  static String idCardFull(String value) => _groupIdCard(_digits(value));

  /// เบอร์โทรแบบปิด — ปิดกลุ่มกลาง เช่น `081-xxx-5678`, `074-xxx-456`, `02-xxx-4567`
  static String phone(String value) {
    final groups = _phoneGroups(_digits(value));
    if (groups.length < 3) {
      // รูปแบบไม่รู้จัก — ปิดทุกตัวยกเว้น 3 ตัวท้าย
      final digits = groups.join();
      if (digits.length <= 3) return 'x' * digits.length;
      return 'x' * (digits.length - 3) + digits.substring(digits.length - 3);
    }
    return [groups[0], 'x' * groups[1].length, groups[2]].join('-');
  }

  /// เบอร์โทรแบบเปิด — เว้นขีดตามรูปแบบไทย เช่น `081-234-5678`, `02-123-4567`
  static String phoneFull(String value) =>
      _phoneGroups(_digits(value)).join('-');

  /// แยกเบอร์เป็นกลุ่มตามรูปแบบที่ใช้กันจริง — มือถือ 10 หลัก 3-3-4,
  /// บ้านกรุงเทพ (0 2) 9 หลัก 2-3-4, บ้านต่างจังหวัด 9 หลัก 3-3-3
  /// ความยาวอื่นคืนก้อนเดียว (ไม่เดารูปแบบ)
  static List<String> _phoneGroups(String digits) {
    if (digits.length == 10) {
      return [
        digits.substring(0, 3),
        digits.substring(3, 6),
        digits.substring(6),
      ];
    }
    if (digits.length == 9) {
      if (digits.startsWith('02')) {
        return [
          digits.substring(0, 2),
          digits.substring(2, 5),
          digits.substring(5),
        ];
      }
      return [
        digits.substring(0, 3),
        digits.substring(3, 6),
        digits.substring(6),
      ];
    }
    return [digits];
  }

  static String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  /// 13 หลัก -> 1-2345-67890-12-3 ; ความยาวอื่นปล่อยผ่านไม่จัดกลุ่ม
  static String _groupIdCard(String value) {
    if (value.length != 13) return value;
    return '${value.substring(0, 1)}-${value.substring(1, 5)}-'
        '${value.substring(5, 10)}-${value.substring(10, 12)}-'
        '${value.substring(12)}';
  }

  static String _maskTail(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');

    if (digits.length <= _maskCount) {
      return 'x' * digits.length;
    }

    final revealCount = digits.length - _maskCount;
    final revealed = digits.substring(0, revealCount);
    final masked = 'x' * _maskCount;

    final groups = <String>[];
    for (var i = 0; i < revealed.length; i += 3) {
      final end = (i + 3 < revealed.length) ? i + 3 : revealed.length;
      groups.add(revealed.substring(i, end));
    }

    // x ไปต่อท้ายกลุ่มสุดท้าย ไม่ขึ้นกลุ่มใหม่
    groups[groups.length - 1] = '${groups.last}$masked';

    return groups.join('-');
  }
}
