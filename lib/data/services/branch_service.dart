import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/crypto_service.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/network/public_dio_client.dart';
import 'package:ameenx/data/models/branch_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@injectable
class BranchService {
  final PublicDioClient
  _publicDio; // public เพราะข้อมูลสาขาไม่ใช่ของสมาชิกคนใดคนหนึ่ง
  final CryptoService _crypto;

  BranchService(this._publicDio, this._crypto);

  Future<List<BranchItem>> getAll() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.branchesList,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return BranchListResponse.fromJson(decrypted).items;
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
