import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/data/models/loan_detail_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/in_memory_session.dart';
import '../../../../core/crypto/crypto_service.dart';

@injectable
class LoanDetailService {
  final DioClient _authDio;
  final CryptoService _crypto;
  final InMemorySession _session;

  LoanDetailService(this._authDio, this._crypto, this._session);

  /// ใช้ step_up_token แนบเอง (override header) เหมือน LoanContactService
  Future<LoanDetailItem> getLoanDetail({required String lcontId}) async {
    final stepUpToken = _session.stepUpToken;
    if (stepUpToken == null || stepUpToken.isEmpty) {
      throw const StepUpTokenInvalidException();
    }

    final request = LoanDetailRequest(lcontId: lcontId);
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.loansDetail,
        data: encrypted.payload.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $stepUpToken'}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return LoanDetailItem.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const StepUpTokenInvalidException();
    if (status == 404) return const MemberProfileNotFoundException();
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
