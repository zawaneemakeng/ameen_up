import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/in_memory_session.dart';
import '../../../../core/crypto/crypto_service.dart';
import '../models/nobook_transaction_models.dart';

@injectable
class AccountTransactionService {
  final DioClient _authDio;
  final CryptoService _crypto;
  final InMemorySession _session;

  AccountTransactionService(this._authDio, this._crypto, this._session);

  /// ใช้ step_up_token แนบเอง (override header) — accountNo ต้องเป็นบัญชีของ user นี้จริง
  Future<AccountHistoryListResponse> getHistory({
    required String accountNo,
    required int year,
    required int month,
  }) async {
    final stepUpToken = _session.stepUpToken;
    if (stepUpToken == null || stepUpToken.isEmpty) {
      throw const StepUpTokenInvalidException();
    }

    final request = AccountHistoryRequest(
      accountNo: accountNo,
      year: year,
      month: month,
    );
    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.accountsHistory,
        data: encrypted.payload.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $stepUpToken'}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return AccountHistoryListResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// รายการเดินบัญชีตามช่วงเดือน — ช่วงเกิน 12 เดือน backend ตอบ 422
  Future<AccountStatementData> getStatement(
    AccountStatementRequest request,
  ) async {
    final decrypted = await _postStatement(
      ApiEndpoints.accountsStatement,
      request,
    );
    return AccountStatementData.fromJson(decrypted);
  }

  /// statement ชุดเดียวกันในรูปแบบ PDF (base64) — backend เป็นคนสร้างไฟล์ให้
  Future<StatementPdfData> getStatementPdf(
    AccountStatementRequest request,
  ) async {
    final decrypted = await _postStatement(
      ApiEndpoints.accountsStatementPdf,
      request,
    );
    return StatementPdfData.fromJson(decrypted);
  }

  /// ทั้ง 2 endpoint รับ payload เดียวกันและใช้ step_up_token เหมือนกัน — รวมไว้ที่เดียว
  Future<Map<String, dynamic>> _postStatement(
    String path,
    AccountStatementRequest request,
  ) async {
    final stepUpToken = _session.stepUpToken;
    if (stepUpToken == null || stepUpToken.isEmpty) {
      throw const StepUpTokenInvalidException();
    }

    final encrypted = await _crypto.encryptRequest(request.toJson());

    try {
      final response = await _authDio.dio.post(
        path,
        data: encrypted.payload.toJson(),
        options: Options(headers: {'Authorization': 'Bearer $stepUpToken'}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      return _crypto.decryptResponse(envelope, encrypted.aesKey);
    } on DioException catch (e) {
      throw _mapStatementError(e);
    }
  }

  /// แยกจาก _mapError เพราะ 422 = ช่วงเดือนไม่ถูกต้อง ซึ่ง /history ไม่มีเคสนี้
  AppException _mapStatementError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const StepUpTokenInvalidException();
    if (status == 404) return const MemberProfileNotFoundException();
    if (status == 422) {
      final detail = e.response?.data?['detail']?.toString();
      return UnknownAppException(
        message: detail ?? 'ช่วงเดือนที่เลือกไม่ถูกต้อง',
      );
    }
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const StepUpTokenInvalidException();
    // 404 ตรงนี้อาจหมายถึง "ไม่ใช่บัญชีของคุณ" ด้วย (กัน enumeration)
    if (status == 404) return const MemberProfileNotFoundException();
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
