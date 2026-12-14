import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/crypto_service.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/network/dio_client.dart';
import 'package:ameenx/data/models/notification_setting_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@injectable
class NotificationSettingService {
  final DioClient _authDio;
  final CryptoService _crypto;

  NotificationSettingService(this._authDio, this._crypto);

  Future<NotificationSetting> get() =>
      _post(ApiEndpoints.notificationSettingsGet, const <String, dynamic>{});

  Future<NotificationSetting> update(
    UpdateNotificationSettingRequest request,
  ) => _post(ApiEndpoints.notificationSettingsUpdate, request.toJson());

  /// ทั้ง 2 endpoint คืน setting ชุดเต็มกลับมาเหมือนกัน เลยใช้ตัวเดียวกันได้
  Future<NotificationSetting> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final encrypted = await _crypto.encryptRequest(body);

    try {
      final response = await _authDio.dio.post(
        path,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return NotificationSetting.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    if (e.response?.statusCode == 401) {
      return const AccessTokenInvalidException();
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }
    return e.commonFailure;
  }
}
