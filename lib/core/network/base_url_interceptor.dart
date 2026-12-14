import 'package:dio/dio.dart';

import '../env/env.dart';

/// ตั้ง baseUrl ใหม่ทุก request จาก [Env.apiBaseUrl]
///
/// Dio อ่าน baseUrl ตอนสร้าง BaseOptions ครั้งเดียว แต่ DioClient/PublicDioClient
/// เป็น lazySingleton ที่ถูกสร้างตั้งแต่ตอน configureDependencies() — ถ้าไม่ตั้งใหม่
/// ตรงนี้ การสลับไป staging ตอนกรอกเลขบัตรบัญชีทดสอบจะไม่มีผลจนกว่าจะปิดแอป
///
/// ต้อง add เป็นตัวแรกของ interceptor chain
class BaseUrlInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.baseUrl = Env.apiBaseUrl;
    handler.next(options);
  }
}
