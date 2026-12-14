import 'package:shared_preferences/shared_preferences.dart';

/// เก็บสถานะว่า user เคยเห็นทัวร์สอนใช้งานหน้าแรกแล้วหรือยัง โชว์แค่ครั้งแรกสุดเท่านั้น
const _kHasSeenHomeTutorialKey = 'has_seen_home_tutorial';

Future<bool> hasSeenHomeTutorial() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_kHasSeenHomeTutorialKey) ?? false;
}

Future<void> markHomeTutorialSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_kHasSeenHomeTutorialKey, true);
}

/// ⚠️ DEBUG ONLY — ใช้ตอน dev/test ให้ tutorial โชว์ใหม่ โดยไม่ต้องลบแอปทั้งเครื่อง
Future<void> resetHomeTutorial() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_kHasSeenHomeTutorialKey);
}
