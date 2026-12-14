import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// เก็บ device_id ที่คงที่ตลอดชีวิตแอป — บน iOS ค่าใน Keychain อาจรอดจากการลบแอป ถ้าต้องการ "ลบแอปแล้วลงใหม่ = เครื่องใหม่" ต้อง reset ตอนเข้า flow provisioning
@lazySingleton
class DeviceIdService {
  static const _key = 'device_id';
  final FlutterSecureStorage _storage;

  DeviceIdService(this._storage);

  Future<String> getOrCreate() async {
    // อ่านไม่ออก = ออกใบใหม่ (เหตุผลที่ต้อง catch อยู่ใน SecureTokenStorage)
    // ปล่อย throw จะพาให้ flow ยืนยันตัวตนพังทั้งเส้น ทั้งที่ออกใบใหม่ก็เดินต่อได้
    String? existing;
    try {
      existing = await _storage.read(key: _key);
    } catch (e) {
      debugPrint('[secure_storage] อ่าน device_id ไม่ได้ จะออกใบใหม่: $e');
    }
    if (existing != null && existing.isNotEmpty) return existing;

    final id = const Uuid().v4();
    await _storage.write(key: _key, value: id);
    return id;
  }

  /// เรียกตอนเข้า flow provisioning ใหม่จริง ๆ ถ้าต้องการบังคับ "เครื่องใหม่"
  Future<void> reset() async {
    try {
      await _storage.delete(key: _key);
    } catch (e) {
      debugPrint('[secure_storage] ลบ device_id ไม่สำเร็จ: $e');
    }
  }
}
