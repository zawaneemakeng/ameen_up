import 'package:ameenx/core/network/server_unreachable_notifier.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../env/env.dart';
import 'base_url_interceptor.dart';

@lazySingleton
class PublicDioClient {
  final Dio dio;

  PublicDioClient._(this.dio);

  @factoryMethod
  static PublicDioClient create(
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
    dio.interceptors.add(serverUnreachableInterceptor);

    if (Env.enableLogging) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          // ⚠️ payload เข้ารหัสอยู่แล้ว จึง log ได้โดยไม่หลุด PII ดิบ (ปิดใน production)
        ),
      );
    }

    return PublicDioClient._(dio);
  }
}
