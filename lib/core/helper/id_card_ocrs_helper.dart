import 'dart:developer' as developer;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class IdCardOcrHelper {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  Future<String> extractIdCardNumber(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final result = await _recognizer.processImage(inputImage);

      // ✅ log ข้อความดิบทั้งหมดที่ OCR อ่านได้ ก่อน parse
      developer.log('OCR raw text:\n${result.text}', name: 'IdCardOcrHelper');

      final idCard = _findIdCardPattern(result.text);

      // ✅ log ผลลัพธ์หลัง parse (เจอ/ไม่เจอ)
      developer.log(
        idCard.isEmpty
            ? 'OCR parse: ไม่เจอเลข 13 หลักในข้อความ'
            : 'OCR parse: เจอเลขบัตร -> $idCard',
        name: 'IdCardOcrHelper',
      );

      return idCard;
    } catch (e, stackTrace) {
      // ✅ log error ตอน OCR ทำงานพัง (เช่น รูปเสีย/format ไม่รองรับ)
      developer.log(
        'OCR ล้มเหลว: $e',
        name: 'IdCardOcrHelper',
        error: e,
        stackTrace: stackTrace,
      );
      return '';
    }
  }

  String _findIdCardPattern(String recognizedText) {
    final digitsOnly = recognizedText.replaceAll(RegExp(r'[^\d]'), ' ');
    final groups = digitsOnly.split(' ').where((s) => s.isNotEmpty).toList();

    // ✅ log ทุกกลุ่มเลขที่เจอ ก่อนตัดสินใจเลือก (ช่วยดูว่ามีกลุ่มไหนใกล้เคียง 13 หลักบ้าง)
    developer.log('OCR digit groups found: $groups', name: 'IdCardOcrHelper');

    for (final group in groups) {
      if (group.length >= 13) {
        return group.substring(0, 13);
      }
    }
    return '';
  }

  void dispose() => _recognizer.close();
}
