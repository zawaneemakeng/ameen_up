import 'package:ameenx/data/models/line_link_models.dart';

abstract class LineLinkRepository {
  /// ขอรหัสใหม่ — ทับใบเดิมเสมอ ใบเก่าที่ยังไม่ได้กดส่งจะใช้ไม่ได้ทันที
  Future<LineLinkCode> createCode();

  Future<LineLinkStatus> status();

  /// คืน false ถ้าไม่ได้ผูกอยู่แล้ว (กดซ้ำ) ไม่ใช่ error
  Future<bool> unlink();

  /// ยื่นตั๋วที่ได้จาก deep link ของริชเมนู LINE — ตั๋วใช้ไม่ได้จะคืน linked=false พร้อม reason
  Future<LineLinkClaimResult> claim(String ticket);
}
