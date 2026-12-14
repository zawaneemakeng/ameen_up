import 'package:flutter/services.dart';

/// ความยาวเบอร์โทรที่ระบบรับ — ใช้ทั้งตอน format และตอน validate ให้ตรงกันเสมอ
const int phoneDigitLength = 10;

/// จัดรูปแบบเบอร์โทรศัพท์ไทย ให้แสดงเป็น xxx-xxx-xxxx ระหว่างพิมพ์
class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    final trimmed = digitsOnly.length > phoneDigitLength
        ? digitsOnly.substring(0, phoneDigitLength)
        : digitsOnly;

    final buffer = StringBuffer();
    for (int i = 0; i < trimmed.length; i++) {
      buffer.write(trimmed[i]);
      // แทรกขีดหลังหลักที่ 3 และหลักที่ 6 (xxx-xxx-xxxx)
      if (i == 2 || i == 5) {
        if (i != trimmed.length - 1) buffer.write('-');
      }
    }

    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// ดึงเฉพาะตัวเลข (ไม่มีขีด) ไว้ใช้ตอน validate หรือส่งค่าจริง
String stripPhoneDashes(String value) {
  return value.replaceAll(RegExp(r'[^0-9]'), '');
}
