import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/crypto/crypto_service.dart';
import '../../../../core/error/auth_exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/news_models.dart';

@injectable
class NewsService {
  final DioClient
  _authDio; // ใช้ authDio เพราะต้องมี access_token (แนบอัตโนมัติผ่าน AuthInterceptor)
  final CryptoService _crypto;

  NewsService(this._authDio, this._crypto);

  Future<NewsListResponse> getList() async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.newsList,
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return NewsListResponse.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<NewsDetail> getDetail(String newsId) async {
    final encrypted = await _crypto.encryptRequest(const <String, dynamic>{});

    try {
      final response = await _authDio.dio.post(
        ApiEndpoints.newsDetail(newsId),
        data: encrypted.payload.toJson(),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      final decrypted = _crypto.decryptResponse(envelope, encrypted.aesKey);
      return NewsDetail.fromJson(decrypted);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const AccessTokenInvalidException();
    if (status == 404) return const NewsNotFoundException();
    if (_isConnectionError(e)) return const NetworkException();
    return e.commonFailure;
  }

  bool _isConnectionError(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError;
}
