import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/crypto_service.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/network/public_dio_client.dart';
import 'package:ameenx/data/models/welfare_promotion_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@injectable
class WelfarePromotionService {
  // public เพราะเป็นข้อมูลประชาสัมพันธ์ ไม่ใช่ข้อมูลการเงินสมาชิก — ไม่ต้องแนบ step_up_token
  final PublicDioClient _publicDio;
  final CryptoService _crypto;

  WelfarePromotionService(this._publicDio, this._crypto);

  Future<List<WelfarePromotionItem>> getPromotions() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _publicDio.dio.post(
        ApiEndpoints.welfarePromotionsList,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return WelfarePromotionListResponse.fromJson(decrypted).items;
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
