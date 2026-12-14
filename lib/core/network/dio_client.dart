import 'package:ameenx/core/network/server_unreachable_notifier.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../env/env.dart';
import 'auth_interceptor.dart';
import 'base_url_interceptor.dart';

@lazySingleton
class DioClient {
  final Dio dio;

  DioClient._(this.dio);

  @factoryMethod
  static DioClient create(
    AuthInterceptor authInterceptor,
    ServerUnreachableInterceptor serverUnreachableInterceptor,
  ) {
    final dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: Duration(milliseconds: Env.connectTimeoutMs),
        receiveTimeout: Duration(milliseconds: Env.receiveTimeoutMs),
        contentType: 'application/json',
      ),
    );

    // ต้องมาก่อนตัวอื่น — สลับ baseUrl ไป staging ตอนใช้บัญชีทดสอบ
    dio.interceptors.add(BaseUrlInterceptor());
    dio.interceptors.add(authInterceptor);
    dio.interceptors.add(serverUnreachableInterceptor);
    authInterceptor.attachDio(dio);

    if (Env.enableLogging) {
      dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }

    return DioClient._(dio);
  }
}
