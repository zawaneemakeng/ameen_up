import 'package:ameenx/core/helper/member_id_formatter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

String _format(String typed) {
  // จำลองการพิมพ์ทีละตัว ผ่าน formatter ชุดเดียวกับที่หน้าใช้
  final digits = FilteringTextInputFormatter.digitsOnly;
  final member = MemberIdFormatter();
  var value = TextEditingValue.empty;
  for (final ch in typed.split('')) {
    final next = TextEditingValue(
      text: value.text + ch,
      selection: TextSelection.collapsed(offset: value.text.length + 1),
    );
    final filtered = digits.formatEditUpdate(value, next);
    value = member.formatEditUpdate(value, filtered);
  }
  return value.text;
}

void main() {
  test('ขีดเป็น 3-2-5 และช่วงกลางออกมาเป็น 01', () {
    expect(_format('0010100001'), '001-01-00001');
  });

  test('พิมพ์ช่วงกลางเป็นเลขอื่น ก็ถูกบังคับกลับเป็น 01', () {
    expect(_format('0019900001'), '001-01-00001');
    expect(_format('0024500123'), '002-01-00123');
  });

  test('วางค่าทั้งก้อนที่ช่วงกลางผิด ก็ถูกบังคับเป็น 01', () {
    final pasted = MemberIdFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '0027700123'),
    );
    expect(pasted.text, '002-01-00123');
  });

  test('ตัดที่ 10 หลัก ไม่ให้เกิน', () {
    expect(_format('00101000019999'), '001-01-00001');
  });

  test('ยังพิมพ์ไม่ครบ ไม่มีขีดห้อยท้าย', () {
    expect(_format('0'), '0');
    expect(_format('001'), '001');
    expect(_format('00101'), '001-01');
  });

  test('hasValidMemberIdMiddle เช็คช่วงกลาง', () {
    expect(hasValidMemberIdMiddle('0010100001'), isTrue);
    expect(hasValidMemberIdMiddle('0019900001'), isFalse);
    expect(hasValidMemberIdMiddle('001'), isFalse);
  });
}
