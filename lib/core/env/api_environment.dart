import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'env.dart';

/// สลับปลายทาง API ระหว่าง production กับ staging ตาม "บัญชีทดสอบ"
///
/// เลขบัตรของบัญชีทดสอบมีข้อมูลแค่ใน DB staging และ production ไม่ได้ตั้ง DEMO_ID_CARD
/// ไว้ จึงต้องย้ายไปคุยกับ staging ทั้ง flow — และต้องจำข้ามการเปิดแอป เพราะรอบหน้า
/// ผู้ใช้เข้าด้วย PIN ไม่ได้กรอกเลขบัตรอีก
///
/// ⚠️ ข้อมูลสมาชิกจริงอยู่ที่ production/DB co_ameen_nkh — ฝั่งทดสอบไม่แตะเลย
const _kUseStagingApiKey = 'use_staging_api';

/// เรียกใน main() หลัง dotenv.load() และก่อน configureDependencies()
Future<void> restoreApiEnvironment() async {
  final prefs = await SharedPreferences.getInstance();
  Env.useStagingApi(prefs.getBool(_kUseStagingApiKey) ?? false);
  _log();
}

/// ตั้งปลายทาง API แล้วจำไว้ — เรียกทุกครั้งที่ผู้ใช้กรอกเลขบัตรประชาชน
/// (ทั้ง flow สมัครและ flow ลืม PIN) ส่ง false เพื่อกลับไป production
Future<void> setUseStagingApi(bool value) async {
  if (Env.isStagingApi == value) return;

  Env.useStagingApi(value);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kUseStagingApiKey, value);
  _log();
}

void _log() {
  if (kDebugMode) {
    debugPrint(
      '[api] ${Env.isStagingApi ? "STAGING (บัญชีทดสอบ)" : "PRODUCTION"} '
      '→ ${Env.apiBaseUrl}',
    );
  }
}
