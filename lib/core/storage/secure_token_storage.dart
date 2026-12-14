import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// เก็บเฉพาะ refresh_token ลง secure storage (token อื่นเป็น short-lived เก็บใน memory พอ)
@lazySingleton
class SecureTokenStorage {
  static const _refreshTokenKey = 'refresh_token';

  final FlutterSecureStorage _storage;

  SecureTokenStorage(this._storage);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshTokenKey, value: token);

  /// อ่านไม่ออก = ถือว่าไม่มี token (คืน null) ไม่ throw ต่อ
  ///
  /// ⚠️ อย่าเอา try/catch ออก — บน Android คีย์อยู่ใน AndroidKeyStore แต่ ciphertext
  /// อยู่ใน SharedPreferences ถ้าคีย์หายแต่ไฟล์ยังอยู่ read() จะ throw ทุกครั้ง
  /// แล้ว exception จะหลุดออกจาก BootstrapBloc จน bloc ไม่ emit state ไหนเลย ->
  /// SplashPage รอตลอดกาล ค้างหน้าโลโก้หมุน และ Crashlytics ไม่จับเพราะไม่ crash
  Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (e) {
      debugPrint('[secure_storage] อ่าน refresh_token ไม่ได้ ถือว่าไม่มี session: $e');
      await clear(); // ลบของที่อ่านไม่ออก ไม่งั้นรอบหน้า throw ซ้ำที่เดิม
      return null;
    }
  }

  Future<bool> hasRefreshToken() async {
    final token = await getRefreshToken();
    return token != null && token.isNotEmpty;
  }

  /// ล้าง session — เรียกตอนโดน 401 revoked/expired หรือ user logout
  ///
  /// กลืน error ทิ้ง: ออกจากระบบต้องสำเร็จเสมอ ไม่งั้นผู้ใช้ค้างกึ่งๆ ออกไม่ได้เข้าไม่ได้
  Future<void> clear() async {
    try {
      await _storage.delete(key: _refreshTokenKey);
    } catch (e) {
      debugPrint('[secure_storage] ลบ refresh_token ไม่สำเร็จ: $e');
    }
  }
}
