import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/crypto_service.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/network/dio_client.dart';
import 'package:ameenx/data/models/member_photo_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@injectable
class MemberPhotoService {
  final DioClient _authDio;
  final CryptoService _crypto;

  MemberPhotoService(this._authDio, this._crypto);

  /// ใช้ access_token เฉยๆ พอ (แนบอัตโนมัติผ่าน AuthInterceptor) — ไม่ต้อง step-up
  Future<MemberPhotoResponse> getPhoto() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.memberPhoto,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return MemberPhotoResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// [imageBase64] ต้องถูกบีบอัด/ย่อขนาดมาก่อนแล้วจากฝั่ง client เสมอ
  Future<MemberPhotoResponse> upload(String imageBase64) async {
    final encrypted = await _crypto.encryptRequest({
      'image_base64': imageBase64,
    });

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.memberPhotoUpload,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return MemberPhotoResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (status == 413) {
      return const UnknownAppException(
        message: 'รูปภาพมีขนาดใหญ่เกินไป กรุณาลองใหม่อีกครั้ง',
      );
    }
    if (status == 422) {
      return const UnknownAppException(message: 'รูปภาพไม่ถูกต้อง');
    }
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
