import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:local_auth/local_auth.dart';

enum BiometricAuthResult { success, notEnrolled, notSupported, failed }

enum BiometricIconType { faceId, fingerprint, generic }

/// ครอบ package local_auth — ไม่ throw ออกไปให้ UI แต่แปลงเป็น [BiometricAuthResult]
@lazySingleton
class LocalAuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// เช็คว่า hardware/OS รองรับ biometric ไหม (ไม่ได้เช็คว่าลงทะเบียนแล้วหรือยัง)
  Future<bool> isDeviceSupported() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final deviceSupported = await _auth.isDeviceSupported();
      return canCheck && deviceSupported;
    } catch (e, st) {
      debugPrint('[LocalAuthService] isDeviceSupported() failed: $e\n$st');
      return false;
    }
  }

  /// เปิด prompt ยืนยันตัวตนด้วย biometric — ใช้ตอนเปิดใช้งานครั้งแรก และตอน step-up
  Future<BiometricAuthResult> authenticate({
    String reason = 'ยืนยันตัวตนเพื่อใช้งานแอป',
  }) async {
    try {
      final success = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly:
            true, // ห้าม fallback ไปรหัสผ่านเครื่อง (PIN/pattern ของมือถือ) เด็ดขาด
        persistAcrossBackgrounding:
            true, // แอปสลับไปพื้นหลังกลางคันไม่ยกเลิก prompt ทันที (ชื่อเดิมคือ stickyAuth ใน local_auth <3.0.0)
      );
      return success ? BiometricAuthResult.success : BiometricAuthResult.failed;
    } catch (e, st) {
      // เช็คจาก e.toString() เพราะ type/field ของ exception ยังไม่นิ่งในทุก sub-package
      debugPrint('[LocalAuthService] authenticate() failed: $e\n$st');

      final message = e.toString();
      if (message.contains('noBiometricsEnrolled') ||
          message.contains('NotEnrolled')) {
        return BiometricAuthResult.notEnrolled;
      }
      if (message.contains('noHardware') || message.contains('NotAvailable')) {
        return BiometricAuthResult.notSupported;
      }
      return BiometricAuthResult.failed;
    }
  }

  /// biometric ชนิดที่ลงทะเบียนไว้จริง — ใช้เลือกไอคอนให้ตรงเครื่อง (เรียกได้เฉพาะตอน [isDeviceSupported] คืน true)
  Future<BiometricIconType> getAvailableBiometricIcon() async {
    try {
      final types = await _auth.getAvailableBiometrics();
      if (types.contains(BiometricType.face)) return BiometricIconType.faceId;
      if (types.contains(BiometricType.fingerprint) ||
          types.contains(BiometricType.strong) ||
          types.contains(BiometricType.weak)) {
        return BiometricIconType.fingerprint;
      }
      return BiometricIconType.generic;
    } catch (e, st) {
      debugPrint(
        '[LocalAuthService] getAvailableBiometricIcon() failed: $e\n$st',
      );
      return BiometricIconType.generic;
    }
  }
}
