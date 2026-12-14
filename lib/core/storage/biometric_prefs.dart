import 'package:shared_preferences/shared_preferences.dart';

/// เก็บสถานะแยกกัน: hasShownBiometricPrompt (เคยถามแล้วหรือยัง) และ isBiometricEnabled (user เปิดใช้งานจริงไหม)
const _kHasShownBiometricPromptKey = 'has_shown_biometric_prompt';
const _kBiometricEnabledKey = 'biometric_enabled';

Future<bool> hasShownBiometricPrompt() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_kHasShownBiometricPromptKey) ?? false;
}

Future<void> markBiometricPromptShown() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kHasShownBiometricPromptKey, true);
}

Future<bool> isBiometricEnabled() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_kBiometricEnabledKey) ?? false;
}

Future<void> setBiometricEnabled(bool enabled) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kBiometricEnabledKey, enabled);
}

/// ล้างสถานะ biometric ทั้งชุด — เรียกทุกครั้งที่ session จบ (logout / โดนเด้งออก)
///
/// ⚠️ ทั้งสอง key ต้องหายไปพร้อมกัน ไม่ใช่แค่ isBiometricEnabled:
/// ถ้าเหลือ hasShownBiometricPrompt ไว้ คนถัดไปที่ล็อกอินบนเครื่องนี้จะไม่เคยถูกถาม
/// ให้เปิด biometric เลย เพราะ Layout เช็ค flag นี้ตัวเดียวว่า "เคยถามแล้ว"
Future<void> clearBiometricPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kBiometricEnabledKey);
  await prefs.remove(_kHasShownBiometricPromptKey);
}

/// ⚠️ DEBUG ONLY — ล้าง flag "เคยถามแล้ว" ทิ้ง ใช้ตอน dev/test ให้ bottom sheet โผล่ใหม่ (ไม่กระทบ isBiometricEnabled)
Future<void> resetBiometricPrompt() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kHasShownBiometricPromptKey);
}
