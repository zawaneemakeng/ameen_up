// lib/core/utils/thai_date_utils.dart
class ThaiDateUtils {
  ThaiDateUtils._();

  static int toBuddhistYear(int ceYear) => ceYear + 543;

  static String formatDateShort(DateTime date) {
    final local = date.toLocal();
    final buddhistYear = toBuddhistYear(local.year);
    final shortYear = (buddhistYear % 100).toString().padLeft(2, '0');
    return '${local.day} ${thaiMonthShort[local.month - 1]} $shortYear';
  }

  /// เหมือน formatDateShort แต่ปีเต็ม 4 หลัก — ใช้กับหน้าที่ต้องการความชัดเจนสูง
  static String formatDateFull(DateTime date) {
    final local = date.toLocal();
    final buddhistYear = toBuddhistYear(local.year);
    return '${local.day} ${thaiMonthShort[local.month - 1]} $buddhistYear';
  }

  static String formatTime(DateTime date) {
    final local = date.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// key ไว้ group รายการที่อยู่วันเดียวกัน (ไม่สนเวลา)
  static String dateKey(DateTime date) {
    final local = date.toLocal();
    return '${local.year}-${local.month}-${local.day}';
  }

  /// "วันนี้" / "เมื่อวาน" / "15 พ.ค. 69"
  static String dateGroupLabel(DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(local.year, local.month, local.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'วันนี้';
    if (diff == 1) return 'เมื่อวาน';
    return formatDateShort(local);
  }
}

const thaiMonthShort = [
  'ม.ค.',
  'ก.พ.',
  'มี.ค.',
  'เม.ย.',
  'พ.ค.',
  'มิ.ย.',
  'ก.ค.',
  'ส.ค.',
  'ก.ย.',
  'ต.ค.',
  'พ.ย.',
  'ธ.ค.',
];
const List<String> thaiMonthFull = [
  'มกราคม',
  'กุมภาพันธ์',
  'มีนาคม',
  'เมษายน',
  'พฤษภาคม',
  'มิถุนายน',
  'กรกฎาคม',
  'สิงหาคม',
  'กันยายน',
  'ตุลาคม',
  'พฤศจิกายน',
  'ธันวาคม',
];
