import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/crypto/crypto_service.dart';
import '../../core/crypto/encrypted_envelope.dart';
import '../../core/error/auth_exceptions.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/public_dio_client.dart';
import '../models/change_pin_models.dart';
import '../models/refresh_token_models.dart';
import '../models/step_up_models.dart';

/// ชั้น service: ยิง API คืนข้อมูล/exception typed ไม่มี business logic (อยู่ที่ repository) — เหลือแค่ endpoint ที่ต้อง login
@injectable
class AuthService {
  final PublicDioClient _publicDio;
  final DioClient _authDio;
  final CryptoService _crypto;

  AuthService(this._publicDio, this._authDio, this._crypto);

  /// ใช้ตอน bootstrap — skipGlobalConnectionDialog: true เพราะ bootstrap มี dialog ต่อ server ไม่ได้ของตัวเอง
  Future<RefreshTokenResponseData> refresh(String refreshToken) async {
    final request = RefreshTokenRequest(refreshToken: refreshToken);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.refresh,
        data: encrypted.payload.toJson(),
        options: Options(extra: {'skipGlobalConnectionDialog': true}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return RefreshTokenResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapRefreshError(e);
    }
  }

  /// ใช้ authDio (แนบ access_token อัตโนมัติผ่าน AuthInterceptor)
  Future<StepUpResponseData> stepUp(String pin) async {
    final request = StepUpRequest(pin: pin);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.stepUp,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return StepUpResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapStepUpError(e);
    }
  }

  /// ใช้ _authDio เหมือน stepUp() — เปลี่ยน PIN พิสูจน์ตัวตนในตัวอยู่แล้ว ไม่ต้อง step-up ซ้ำ
  Future<ChangePinResponseData> changePin({
    required String oldPin,
    required String newPin,
  }) async {
    final request = ChangePinRequest(oldPin: oldPin, newPin: newPin);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.changePin,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return ChangePinResponseData.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapChangePinError(e);
    }
  }

  /// revoke refresh_token ทั้งหมดที่ฝั่ง server จริง ไม่ใช่แค่ล้าง local storage
  Future<void> logout() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      await _authDio.dio.post(
        ApiEndpoints.logout,
        data: encrypted.payload.toJson(),
      );
    } on DioException catch (e) {
      throw _mapLogoutError(e);
    }
  }

  // ---------------- error mapping ----------------

  AppException _mapRefreshError(DioException e) {
    final status = e.response?.statusCode;
    final detail = e.response?.data?['detail']?.toString() ?? '';
    if (status == 401) {
      if (detail.contains('อุปกรณ์อื่น')) {
        return const RefreshTokenRevokedException();
      }
      if (detail.contains('หมดอายุ')) {
        return const RefreshTokenExpiredException();
      }
      return const RefreshTokenInvalidException();
    }
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapStepUpError(DioException e) {
    final status = e.response?.statusCode;
    final detail = e.response?.data?['detail']?.toString() ?? '';
    if (status == 401) {
      // ส่ง detail จริงจาก backend ต่อ เพราะอาจมีคำเตือน "เหลืออีก 1 ครั้ง" แนบมา
      if (detail.contains('PIN')) {
        return InvalidPinException(
          message: detail.isNotEmpty ? detail : 'PIN ไม่ถูกต้อง',
        );
      }
      return const AccessTokenInvalidException();
    }
    // 403 = PIN ผิดครบ 5 ครั้ง ถูกล็อก (backend เคลียร์ pin_hash + revoke token แล้ว)
    if (status == 403) {
      return PinLockedException(
        message: detail.isNotEmpty
            ? detail
            : 'PIN ผิดครบ 5 ครั้ง เพื่อความปลอดภัยของท่าน กรุณายืนยันตัวตนใหม่อีกครั้ง',
      );
    }
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapChangePinError(DioException e) {
    final status = e.response?.statusCode;
    final detail = e.response?.data?['detail']?.toString() ?? '';
    if (status == 401) {
      // ส่ง detail จริงจาก backend ต่อเลย เหมือน _mapStepUpError (อาจมีคำเตือน "เหลืออีก 1 ครั้ง...")
      return InvalidCurrentPinException(
        message: detail.isNotEmpty ? detail : 'PIN เดิมไม่ถูกต้อง',
      );
    }
    // 403 = PIN เดิมผิดครบ 5 ครั้ง ถูกล็อก (เหมือน step-up ด้านบน ใช้ตัวนับร่วมกัน)
    if (status == 403) {
      return PinLockedException(
        message: detail.isNotEmpty
            ? detail
            : 'PIN ผิดครบ 5 ครั้ง เพื่อความปลอดภัยของท่าน กรุณายืนยันตัวตนใหม่อีกครั้ง',
      );
    }
    if (status == 422) {
      // backend แยก 2 เคสด้วย detail message: "ซ้ำ PIN เดิม" กับ "ไม่ผ่าน policy"
      if (detail.contains('ซ้ำ')) return const SamePinException();
      return PinPolicyException(
        detail.isNotEmpty ? detail : 'PIN ไม่ผ่านเงื่อนไขที่กำหนด',
      );
    }
    if (status == 429) return e.rateLimited;
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }

  /// repository ชั้นบนเมิน exception นี้แล้วล้าง local storage ต่ออยู่ดี — map ไว้เผื่อเอาไป log
  AppException _mapLogoutError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (e.isConnectionError) return const NetworkException();
    return e.commonFailure;
  }
}
