import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// แกะเลขบัตรประชาชน 13 หลักออกจากข้อความที่ OCR อ่านได้จากรูปบัตร — ใช้ TextRecognitionScript.latin เพราะเลขบัตรเป็นเลขอารบิกเสมอ
class IdCardOcrHelper {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// คืนเลขบัตร 13 หลักถ้าหาเจอ หรือ empty string ถ้าอ่านไม่ออก/ไม่เจอ (ไม่ throw error)
  Future<String> extractIdCardNumber(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final result = await _recognizer.processImage(inputImage);
      return _findIdCardPattern(result.text);
    } catch (_) {
      return '';
    }
  }

  /// strip ตัวที่ไม่ใช่ตัวเลขทิ้งก่อน (OCR อาจอ่านขีดเพี้ยนเป็นช่องว่าง) แล้วหากลุ่มเลข 13 หลักติดกัน
  String _findIdCardPattern(String recognizedText) {
    final digitsOnly = recognizedText.replaceAll(RegExp(r'[^\d]'), ' ');
    final groups = digitsOnly.split(' ').where((s) => s.isNotEmpty);

    // เผื่อ OCR อ่านติดกันยาวกว่า 13 — เอาก้อนแรกที่ยาว >= 13 แล้วตัดเอาแค่ 13 ตัวแรก
    for (final group in groups) {
      if (group.length >= 13) {
        return group.substring(0, 13);
      }
    }
    return '';
  }

  void dispose() => _recognizer.close();
}
