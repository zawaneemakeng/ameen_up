import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/in_memory_session.dart';
import '../../../../core/crypto/crypto_service.dart';
import '../models/member_models.dart';

@injectable
class MemberService {
  final DioClient _authDio;
  final CryptoService _crypto;
  final InMemorySession _session;

  MemberService(this._authDio, this._crypto, this._session);

  /// ใช้ access_token (แนบอัตโนมัติผ่าน AuthInterceptor) — ไม่ต้องผ่าน PIN
  Future<MemberBasicResponse> getBasic() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.memberBasic,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return MemberBasicResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapBasicError(e);
    }
  }

  /// ใช้ step_up_token แนบเอง (override header) — endpoint นี้ต้องผ่าน PIN (step-up) มาก่อนเสมอ
  Future<MemberDetailResponse> getDetail() async {
    final stepUpToken = _session.stepUpToken;
    if (stepUpToken == null || stepUpToken.isEmpty) {
      // กันยิง request ทั้งที่รู้อยู่แล้วว่าไม่มี step_up_token แทนที่จะรอ 401 จาก backend
      throw const StepUpTokenInvalidException();
    }

    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.memberDetail,
        data: encrypted.payload.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $stepUpToken'}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return MemberDetailResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapDetailError(e);
    }
  }

  // ---------------- error mapping ----------------

  AppException _mapBasicError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (status == 404) return const MemberProfileNotFoundException();
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapDetailError(DioException e) {
    final status = e.response?.statusCode;
    final detail = e.response?.data?['detail']?.toString() ?? '';
    if (status == 401) {
      // แยกไว้เผื่ออนาคตอยากแสดงข้อความต่างกัน (ตอนนี้ backend ตอบ 401 เดียวกัน)
      if (detail.isNotEmpty) return const StepUpTokenInvalidException();
      return const StepUpTokenInvalidException();
    }
    if (status == 404) return const MemberProfileNotFoundException();
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
