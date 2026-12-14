// เดิมชื่อ announcement_service.dart — แก้ตาม backend เปลี่ยน endpoint (2026-08-20)
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/crypto/crypto_service.dart';
import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/public_dio_client.dart';
import '../models/emergency_alert_models.dart';

@injectable
class EmergencyAlertService {
  final PublicDioClient _publicDio; // public เพราะไม่ต้อง login
  final CryptoService _crypto;

  EmergencyAlertService(this._publicDio, this._crypto);

  Future<List<EmergencyAlertItem>> getActive() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.emergencyAlertsActive,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return EmergencyAlertListResponse.fromJson(decrypted).items;
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }
    return e.commonFailure;
  }
}
