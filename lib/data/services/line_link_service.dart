import 'package:ameenx/core/constants/api_endpoints.dart';
import 'package:ameenx/core/crypto/crypto_service.dart';
import 'package:ameenx/core/crypto/encrypted_envelope.dart';
import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/network/dio_client.dart';
import 'package:ameenx/data/models/line_link_models.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@injectable
class LineLinkService {
  final DioClient _authDio;
  final CryptoService _crypto;

  LineLinkService(this._authDio, this._crypto);

  Future<LineLinkCode> createCode() async =>
      LineLinkCode.fromJson(await _post(ApiEndpoints.lineLinkCreateCode));

  Future<LineLinkStatus> status() async =>
      LineLinkStatus.fromJson(await _post(ApiEndpoints.lineLinkStatus));

  /// คืน true ถ้ามีการผูกให้ยกเลิกจริง — false = ไม่ได้ผูกอยู่แล้ว (กดซ้ำ) ไม่ใช่ error
  Future<bool> unlink() async =>
      (await _post(ApiEndpoints.lineLinkUnlink))['unlinked'] as bool;

  /// ยื่นตั๋วจากริชเมนู — ตั๋วใช้ไม่ได้ (หมดอายุ/ถูกใช้แล้ว) ไม่ใช่ error ของ HTTP
  /// server ตอบ 200 พร้อม reason มาเสมอ ให้ UI เลือกข้อความเอง
  Future<LineLinkClaimResult> claim(String ticket) async =>
      LineLinkClaimResult.fromJson(
        await _post(ApiEndpoints.lineLinkClaim, body: {'ticket': ticket}),
      );

  /// 3 endpoint แรกไม่รับ body อะไรเลย ส่ง object ว่างไปเพื่อแลก AES key เท่านั้น
  Future<Map<String, dynamic>> _post(
    String path, {
    Map<String, dynamic> body = const <String, dynamic>{},
  }) async {
    final encrypted = await _crypto.encryptRequest(body);

    try {
      final response = await _authDio.dio.post(
        path,
        data: encrypted.payload.toJson(),
        // ⚠️ 503 ของ /line-link/create-code แปลว่า "ยังไม่ได้ตั้งค่า LINE OA" ไม่ใช่
        // ปิดปรับปรุง ถ้าไม่กันไว้ interceptor จะเด้ง dialog ระบบปิดปรับปรุงเต็มจอ
        // ทับข้อความจริงที่หน้านี้อยากบอก (ดู ServerUnreachableInterceptor)
        options: Options(extra: {'skipGlobalConnectionDialog': true}),
      );
      final envelope = EncryptedResponse.fromJson(response.data);
      return _crypto.decryptResponse(envelope, encrypted.aesKey);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  AppException _mapError(DioException e) {
    if (e.response?.statusCode == 401) {
      return const AccessTokenInvalidException();
    }
    // 503 = ฝั่ง server ยังไม่ได้ตั้ง LINE_OA_BASIC_ID ไม่ใช่ความผิดผู้ใช้
    // และกดซ้ำกี่ครั้งก็ไม่หาย ต้องบอกให้ติดต่อสหกรณ์แทนที่จะให้ลองใหม่
    if (e.response?.statusCode == 503) {
      return const LineNotConfiguredException();
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const NetworkException();
    }
    return e.commonFailure;
  }
}
