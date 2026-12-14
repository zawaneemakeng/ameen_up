import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/crypto_service.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/network/dio_client.dart';
import 'package:ameenx/data/models/notification_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// กล่องแจ้งเตือน — ทุกเส้นต้อง access_token เท่านั้น ไม่ต้อง step-up
@injectable
class NotificationService {
  final DioClient _authDio;
  final CryptoService _crypto;

  NotificationService(this._authDio, this._crypto);

  Future<NotificationListResponse> getList() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.notificationsList,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return NotificationListResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// คืนจำนวนที่ยังไม่อ่านหลังกดอ่านแล้ว (backend คืนมาให้เลย ไม่ต้องยิง list ซ้ำ)
  Future<int> markAsRead(String notificationId) async {
    final request = MarkNotificationReadRequest(notificationId: notificationId);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.notificationsRead,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return decrypted['unread_count'] as int;
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> markAllAsRead() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      await _authDio.dio.post(
        ApiEndpoints.notificationsReadAll,
        data: encrypted.payload.toJson(),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (status == 404) return e.commonFailure;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }
    return e.commonFailure;
  }
}
