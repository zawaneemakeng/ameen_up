/// รวม validation logic ให้ตรงกับ constraint ที่ pydantic บังคับใน `schemas/auth.py` — คืนค่า null = ผ่าน, ไม่ null = error message
class AuthFieldValidators {
  AuthFieldValidators._();

  /// ตรงกับ `mem_id: str = Field(..., min_length=1, max_length=10)`
  static String? validateMemId(String value) {
    if (value.isEmpty) return 'กรุณากรอกเลขที่สมาชิก';
    if (value.length > 10) return 'เลขที่สมาชิกต้องไม่เกิน 10 ตัวอักษร';
    return null;
  }

  /// ตรงกับ `id_card: str = Field(..., min_length=13, max_length=13)` + field_validator ที่บังคับเป็นตัวเลขล้วน
  static String? validateIdCard(String value) {
    if (value.length != 13) return 'เลขบัตรประชาชนต้องมี 13 หลัก';
    if (!RegExp(r'^\d{13}$').hasMatch(value)) {
      return 'เลขบัตรประชาชนต้องเป็นตัวเลขเท่านั้น';
    }
    return null;
  }

  /// ตรงกับ `birth_date: date` — ต้องเป็นรูปแบบที่ pydantic date parse ได้ (ISO 8601: YYYY-MM-DD)
  static String? validateBirthDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return 'รูปแบบวันเกิดต้องเป็น YYYY-MM-DD';
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) return 'วันเกิดไม่ถูกต้อง';
    return null;
  }

  /// ตรงกับ `pin: str = Field(..., min_length=6, max_length=6)` ใช้ทั้ง SetPinRequest และ StepUpRequest
  static String? validatePin(String value) {
    if (value.length != 6) return 'PIN ต้องมี 6 หลัก';
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'PIN ต้องเป็นตัวเลขเท่านั้น';
    }
    return null;
  }

  /// เช็ค PIN ที่เดาง่าย ตรงกับ `_is_weak_pin()` ฝั่ง backend — เรียกเฉพาะตอน "ตั้ง PIN ใหม่" เท่านั้น ห้ามเรียกกับ PIN ตอน login/step-up
  static bool isWeakPin(String pin) {
    if (pin.split('').toSet().length == 1) return true;

    final digits = pin.split('').map(int.parse).toList();
    var isAscending = true;
    var isDescending = true;
    for (var i = 0; i < digits.length - 1; i++) {
      if (digits[i + 1] - digits[i] != 1) isAscending = false;
      if (digits[i] - digits[i + 1] != 1) isDescending = false;
    }
    return isAscending || isDescending;
  }

  static const String weakPinMessage = 'PIN นี้เดาง่ายเกินไป กรุณาตั้งรหัสอื่น';

  /// ใช้เฉพาะตอน "ตั้ง PIN ใหม่" — รวม validatePin() + isWeakPin() คืนค่า null = ผ่านทั้งคู่
  static String? validateNewPin(String value) {
    final formatError = validatePin(value);
    if (formatError != null) return formatError;
    if (isWeakPin(value)) return weakPinMessage;
    return null;
  }
}
