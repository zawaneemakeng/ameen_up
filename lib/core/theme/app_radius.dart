import 'package:flutter/material.dart';

/// สเกลความโค้งของมุม (corner radius) ของแอป
///
/// ค่าถูกปรับให้คมขึ้นกว่าดีไซน์เดิมประมาณครึ่งหนึ่ง เพื่อให้หน้าตาแอปต่างออกไป
/// โค้ดใหม่ควรอ้างอิง token พวกนี้ แทนการเขียน `BorderRadius.circular(16)` ตรง ๆ
/// จะได้ปรับทั้งแอปจากที่เดียว
class AppRadius {
  AppRadius._();

  /// 0 – มุมคม ไม่มีความโค้งเลย
  static const double none = 0;

  /// 2 – ชิ้นเล็ก ๆ เช่น แถบ skeleton, badge, indicator
  static const double xs = 2;

  /// 4 – chip, tag, ช่องเล็ก ๆ
  static const double sm = 4;

  /// 6 – ปุ่มรอง, ช่องกรอกข้อมูล
  static const double md = 6;

  /// 8 – การ์ด, กล่องเนื้อหาหลัก, TextField
  static const double lg = 8;

  /// 10 – bottom sheet, dialog, การ์ดใบใหญ่
  static const double xl = 10;

  /// 12 – ปุ่มหลัก (เดิมเป็นทรงแคปซูล)
  static const double xxl = 12;

  /// ทรงแคปซูล/วงกลม – เหลือไว้เฉพาะที่ต้องกลมจริง ๆ เช่น avatar
  static const double pill = 999;

  static BorderRadius all(double r) => BorderRadius.circular(r);

  static BorderRadius top(double r) =>
      BorderRadius.vertical(top: Radius.circular(r));

  static BorderRadius bottom(double r) =>
      BorderRadius.vertical(bottom: Radius.circular(r));
}
