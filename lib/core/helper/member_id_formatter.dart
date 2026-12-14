import 'package:flutter/services.dart';

/// จำนวนหลักของเลขที่สมาชิก (3-2-5)
const int memberIdDigitLength = 10;

/// ช่วงกลางของเลขที่สมาชิกถูกบังคับไว้เป็น "01" เสมอ เช่น 001-01-00001
const String memberIdMiddleSegment = '01';

/// จัดรูปแบบเลขที่สมาชิก 10 หลัก ให้แสดงเป็น xxx-01-xxxxx ระหว่างพิมพ์
///
/// ช่วงกลาง (หลักที่ 4-5) ถูกบังคับเป็น "01" ไม่ว่าผู้ใช้จะพิมพ์หรือวางเลขอะไรมา
/// จึงไม่มีทางกรอกเป็นค่าอื่นได้
class MemberIdFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // เอาเฉพาะตัวเลข ตัดขีดที่แทรกไว้เดิมออกก่อน
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    // จำกัดไม่เกิน 10 หลัก (3-2-5)
    final trimmed = digitsOnly.length > memberIdDigitLength
        ? digitsOnly.substring(0, memberIdDigitLength)
        : digitsOnly;

    final buffer = StringBuffer();
    for (int i = 0; i < trimmed.length; i++) {
      // หลัก index 3 และ 4 = ช่วงกลาง บังคับทับเป็น "01"
      if (i == 3 || i == 4) {
        buffer.write(memberIdMiddleSegment[i - 3]);
      } else {
        buffer.write(trimmed[i]);
      }
      // แทรกขีดหลังหลักที่ 3 และหลักที่ 5 (รวม = หลังตำแหน่ง index 2 และ 4)
      if (i == 2 || i == 4) {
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
String stripMemberIdDashes(String value) {
  return value.replaceAll(RegExp(r'[^0-9]'), '');
}

/// เช็คว่าตัวเลขดิบ 10 หลักมีช่วงกลางเป็น "01" ตามรูปแบบที่กำหนดหรือไม่
/// ใช้กันกรณีค่าถูกเซ็ตเข้า controller โดยไม่ผ่าน [MemberIdFormatter]
bool hasValidMemberIdMiddle(String digitsOnly) {
  if (digitsOnly.length < 5) return false;
  return digitsOnly.substring(3, 5) == memberIdMiddleSegment;
}
