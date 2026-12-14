import 'package:ameenx/core/utils/thai_date_utils.dart';
import 'package:intl/intl.dart';

String formatCurrency(double value) {
  final formatter = NumberFormat.currency(
    locale: 'th_TH',
    symbol: '',
    decimalDigits: 2,
  );
  return formatter.format(value);
}

/// "26 ส.ค. 2569" — วันที่แบบไทยพร้อมปี พ.ศ.
///
/// ⚠️ ห้ามกลับไปใช้ DateFormat('d MMM yy', 'th_TH') — locale th_TH ให้แค่ชื่อเดือน
/// ภาษาไทย แต่ปียังเป็น ค.ศ. อยู่ (intl ไม่แปลงพุทธศักราชให้) ผลคือ 2026 ออกมาเป็น
/// "26" ดูเหมือนปี พ.ศ. 26 ThaiDateUtils แปลง +543 ให้ถูกต้องแล้ว
String formatThaiDate(DateTime date) => ThaiDateUtils.formatDateFull(date);

final numberFormatter = NumberFormat('#,##0.00', 'en_US');
final numberFormatterNoDecimal = NumberFormat('#,##0', 'en_US');
