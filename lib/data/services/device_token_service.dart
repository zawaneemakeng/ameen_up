import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/crypto/crypto_service.dart';
import '../../core/error/auth_exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/device_token_models.dart';

/// เรียก POST /device-tokens/register — ต้องมี access_token เสมอ เรียกซ้ำได้ปลอดภัย (backend upsert ด้วย fcm_token)
@injectable
class DeviceTokenService {
  final DioClient _authDio;
  final CryptoService _crypto;

  DeviceTokenService(this._authDio, this._crypto);

  Future<RegisterDeviceTokenResponse> register({
    required String fcmToken,
    required String platform,
  }) async {
    final request = RegisterDeviceTokenRequest(
      fcmToken: fcmToken,
      platform: platform,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.deviceTokenRegister,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return RegisterDeviceTokenResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
