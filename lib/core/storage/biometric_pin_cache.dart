import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import 'biometric_prefs.dart';

/// เก็บ PIN ที่พิมพ์สำเร็จล่าสุดลง secure storage เพื่อให้ biometric ปลดล็อกแล้วดึงไปใช้ใน flow step-up ปกติ (ไม่มี biometric data ออกนอกเครื่อง)
@lazySingleton
class BiometricPinCache {
  static const _key = 'biometric_cached_pin';

  final FlutterSecureStorage _storage;
  BiometricPinCache(this._storage);

  Future<void> save(String pin) => _storage.write(key: _key, value: pin);

  /// อ่านไม่ออก = ถือว่าไม่มี cache (เหตุผลที่ต้อง catch อยู่ใน SecureTokenStorage)
  /// biometric ที่พังไม่ควรพาหน้า PIN ล้มไปด้วย ผู้ใช้พิมพ์เองได้อยู่แล้ว
  Future<String?> read() async {
    try {
      return await _storage.read(key: _key);
    } catch (e) {
      debugPrint('[secure_storage] อ่าน PIN cache ไม่ได้ ถือว่าไม่มี: $e');
      await clear();
      return null;
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } catch (e) {
      debugPrint('[secure_storage] ลบ PIN cache ไม่สำเร็จ: $e');
    }
  }

  /// ล้างทุกอย่างที่ผูกกับเจ้าของ session นี้ — PIN ที่ cache ไว้ + สถานะเปิด/เคยถาม
  ///
  /// ⚠️ ต้องเรียกทุกครั้งที่ session จบ ไม่ใช่แค่ตอนลงแอปใหม่: ออกจากระบบแล้วให้คนอื่น
  /// ล็อกอินบนเครื่องเดิม ถ้าไม่ล้าง คนใหม่จะได้ biometric ของคนเก่าติดมาทั้งดุ้น —
  /// ปลดล็อกแล้วระบบยิง PIN ของเจ้าของคนก่อนไปให้ และไม่มีใครถามเขาว่าจะเปิดไหม
  Future<void> clearForSessionEnd() async {
    await clear();
    await clearBiometricPrefs();
  }

  /// ⚠️ ต้องเรียกทุกครั้งที่ PIN เปลี่ยน (ตั้งใหม่/เปลี่ยน/ลืม PIN) ไม่งั้น cache ค้าง
  /// PIN เก่า -> biometric ผ่านแต่เด้ง "PIN ไม่ถูกต้อง" ทั้งที่ user ไม่ได้พิมพ์ผิด
  Future<void> updateAfterPinChange(String newPin) async {
    if (await isBiometricEnabled()) {
      await save(newPin);
    } else {
      await clear();
    }
  }
}
