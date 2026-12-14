// เดิมชื่อ policy_service.dart — endpoint เปลี่ยนเป็น /terms-of-service/*
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/crypto/crypto_service.dart';
import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/public_dio_client.dart';
import '../models/terms_of_service_models.dart';

@injectable
class TermsOfServiceService {
  final PublicDioClient _publicDio;

  /// /status กับ /accept ต้องมี access_token — /current กับ /accept-presignup เป็น public
  final DioClient _authDio;

  final CryptoService _crypto;

  TermsOfServiceService(this._publicDio, this._authDio, this._crypto);

  /// ดึงเนื้อหา+version ล่าสุด — public ไม่ต้องมี token ใดๆ
  Future<TermsOfServiceCurrentResponse> getCurrent() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.termsOfServiceCurrent,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return TermsOfServiceCurrentResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// ยอมรับก่อนสมัคร — public คืน policy_accept_token ให้ step 1 แนบต่อ
  Future<AcceptPresignupResponse> acceptPresignup(String version) async {
    final request = AcceptPresignupRequest(version: version);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.termsOfServiceAcceptPresignup,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return AcceptPresignupResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// เช็คว่าสมาชิกที่ login อยู่ยอมรับ version ล่าสุดแล้วหรือยัง — ต้องมี access_token
  Future<TermsOfServiceStatusResponse> getStatus() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.termsOfServiceStatus,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return TermsOfServiceStatusResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// ต้องมี access_token — ⚠️ 409 = version ไม่ใช่ตัวล่าสุด ต้องโหลด /status ใหม่
  Future<void> acceptCurrent(String version) async {
    final request = AcceptPolicyRequest(version: version);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      await _authDio.dio.post(
        ApiEndpoints.termsOfServiceAccept,
        data: encrypted.payload.toJson(),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (status == 404) return const PolicyNotFoundException();
    if (status == 409) return const PolicyVersionMismatchException();
    if (status == 429) return e.rateLimited;
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
