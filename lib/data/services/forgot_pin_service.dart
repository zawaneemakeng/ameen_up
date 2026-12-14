import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/crypto/crypto_service.dart';
import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/public_dio_client.dart';
import '../models/forgot_pin_models.dart';

@injectable
class ForgotPinService {
  final PublicDioClient _publicDio;
  final CryptoService _crypto;

  ForgotPinService(this._publicDio, this._crypto);

  Future<ForgotPinIdCardResponse> verifyIdCard(String idCard) async {
    final request = ForgotPinIdCardRequest(idCard: idCard);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.forgotPinVerifyIdCard,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return ForgotPinIdCardResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ForgotPinMemberIdResponse> verifyMemberId({
    required String memId,
    required String forgotPinIdCardToken,
  }) async {
    final request = ForgotPinMemberIdRequest(memId: memId);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.forgotPinVerifyMemberId,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $forgotPinIdCardToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return ForgotPinMemberIdResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<ForgotPinPhotoResponse> verifyPhoto({
    required String ocrIdCard,
    required String imageBase64,
    required String deviceId,
    required String forgotPinMemberToken,
  }) async {
    final request = ForgotPinPhotoRequest(
      ocrIdCard: ocrIdCard,
      imageBase64: imageBase64,
      deviceId: deviceId,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.forgotPinVerifyPhoto,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $forgotPinMemberToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return ForgotPinPhotoResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ---------------- step D: สั่งส่ง OTP (เรียกซ้ำ = ขอรหัสใหม่) ----------------
  /// ไม่มี field ใน request body — เบอร์ปลายทาง backend ดึงจาก mem_h_member ด้วย
  /// id_card+mem_id ที่อยู่ใน forgotPinPhotoToken เอง (flow นี้ไม่มี step ให้กรอกเบอร์)
  Future<ForgotPinRequestOtpResponse> requestOtp({
    required String forgotPinPhotoToken,
  }) async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.forgotPinRequestOtp,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $forgotPinPhotoToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return ForgotPinRequestOtpResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapRequestOtpError(e);
    }
  }

  // ---------------- step E: ยืนยัน OTP -> ได้ provision_token ----------------
  Future<ForgotPinVerifyOtpResponse> verifyOtp({
    required String otp,
    required String deviceId,
    required String forgotPinPhotoToken,
    String? otpRef,
  }) async {
    final request = ForgotPinVerifyOtpRequest(
      otp: otp,
      deviceId: deviceId,
      otpRef: otpRef,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.forgotPinVerifyOtp,
        data: encrypted.payload.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer $forgotPinPhotoToken'},
        ),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return ForgotPinVerifyOtpResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapVerifyOtpError(e);
    }
  }

  AppException _mapRequestOtpError(DioException e) {
    final status = e.response?.statusCode;
    final detail = e.response?.data?['detail']?.toString() ?? '';
    if (status == 401) {
      // ยืนยันตัวตนผ่าน step C มาแล้ว backend จึงบอกสาเหตุจริงได้ว่าไม่มีเบอร์ในระบบ
      if (detail.contains('ติดต่อเจ้าหน้าที่')) {
        return const PhoneNotRegisteredException();
      }
      return const ChainTokenInvalidException(); // token step C หมดอายุ
    }
    if (status == 502) return const OtpSendFailedException();
    if (status == 429) return e.rateLimited;
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapVerifyOtpError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const InvalidOtpException();
    // 410 = หมดอายุ/ถูกใช้แล้ว -> ต้องกดขอรหัสใหม่ ไม่ใช่กรอกซ้ำ
    if (status == 410) return const OtpExpiredException();
    if (status == 429) return e.rateLimited;
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const MemberNotFoundException();
    if (status == 422) return e.commonFailure;
    if (status == 429) return e.rateLimited;
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
