import 'package:ameenx/core/di/injection.dart';
import 'package:ameenx/core/storage/biometric_pin_cache.dart';
import 'package:ameenx/core/storage/device_id_service.dart';
import 'package:ameenx/core/storage/secure_token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ลงแอปใหม่ = ล้างของที่ค้างจาก install ก่อน
///
/// บน iOS ค่าใน Keychain รอดจากการลบแอปแต่ SharedPreferences ไม่รอด — จับ "install ใหม่"
/// จาก flag ใน prefs ที่หายไปแล้ว แล้วล้าง Keychain ตามให้เข้ากัน
///
/// ⚠️ เพิ่ม key ลง secure storage ต้องมาล้างที่นี่ด้วยทุกครั้ง ไม่งั้นมันรอดข้ามการลบแอป
/// ไปโดยไม่มีใครตามเก็บ
Future<void> checkFirstInstall() async {
  final prefs = await SharedPreferences.getInstance();
  const key = 'has_launched_before';

  final hasLaunchedBefore = prefs.getBool(key) ?? false;
  if (hasLaunchedBefore) return;

  await getIt<SecureTokenStorage>().clear();
  await getIt<BiometricPinCache>()
      .clear(); // PIN ของเจ้าของเครื่องก่อน ห้ามปล่อยค้าง
  await getIt<DeviceIdService>().reset(); // ลงใหม่ = นับเป็นเครื่องใหม่

  await prefs.setBool(key, true);
}
