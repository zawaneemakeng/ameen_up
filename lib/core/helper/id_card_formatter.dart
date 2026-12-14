import 'package:flutter/services.dart';

/// format เลขบัตรประชาชนไทยขณะพิมพ์ให้เป็น x-xxxx-xxxxx-xx-x — ค่าที่ส่ง backend ต้อง digitsOnly เอาขีดออกก่อนเสมอ
class IdCardInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digitsOnly.length > 13
        ? digitsOnly.substring(0, 13)
        : digitsOnly;

    final buffer = StringBuffer();
    for (int i = 0; i < limited.length; i++) {
      buffer.write(limited[i]);
      if (i == 0 || i == 4 || i == 9 || i == 11) {
        if (i != limited.length - 1) buffer.write('-');
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
