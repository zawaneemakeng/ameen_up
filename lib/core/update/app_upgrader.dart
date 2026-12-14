import 'package:flutter/foundation.dart';
import 'package:upgrader/upgrader.dart';

/// ข้อความแจ้งเตือนอัปเดตภาษาไทย — upgrader ไม่มีภาษาไทยในตัว ถ้าไม่ override ทุก key
/// ผู้ใช้จะเห็นข้อความอังกฤษล้วน
class ThaiUpgraderMessages extends UpgraderMessages {
  ThaiUpgraderMessages() : super(code: 'th');

  @override
  String get title => 'มีเวอร์ชันใหม่พร้อมใช้งาน';

  @override
  String get body =>
      'แอป {{appName}} เวอร์ชัน {{currentAppStoreVersion}} พร้อมให้อัปเดตแล้ว ';

  @override
  String get prompt => 'ต้องการอัปเดตตอนนี้เลยไหม';

  @override
  String get buttonTitleUpdate => 'อัปเดตเลย';

  @override
  String get buttonTitleLater => 'ไว้ทีหลัง';

  @override
  String get buttonTitleIgnore => 'ข้ามเวอร์ชันนี้';

  @override
  String get releaseNotes => 'มีอะไรใหม่';
}

/// ตัวเช็คเวอร์ชันใหม่จาก App Store / Play Store
///
/// ⚠️ ค้นหาแอปจาก bundle id / package name และอ่านจากหน้าสโตร์จริงเท่านั้น — แอปที่ยัง
/// ไม่ publish จะหาไม่เจอแล้วเงียบไปเฉยๆ ไม่ error พอ publish แล้วทำงานเองไม่ต้องแก้โค้ด
final appUpgrader = Upgrader(
  messages: ThaiUpgraderMessages(),
  languageCode: 'th',
  countryCode: 'TH',

  // เตือนซ้ำทุกวัน — ดีฟอลต์ 3 วันนานไปสำหรับแอปการเงินที่มักมีแก้ความปลอดภัยมาด้วย
  durationUntilAlertAgain: const Duration(days: 1),

  // เช็คซ้ำตอนสลับกลับเข้าแอป ไม่ใช่แค่ตอนเปิดครั้งแรก
  checkOnResume: true,

  debugLogging: kDebugMode,
);
