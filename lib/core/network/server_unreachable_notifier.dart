import 'dart:async';

import 'package:ameenx/core/error/dio_error_helper.dart';
import 'package:ameenx/core/network/connection_error_kind.dart';
import 'package:ameenx/core/network/server_unreachable_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// เด้ง dialog เฉพาะ error ที่ไม่ได้อยู่ที่ผู้ใช้: ต่อ server ไม่ติดเลย กับ 502/503/504
/// (ใส่ไว้ทั้ง DioClient และ PublicDioClient, ไม่ swallow error)
///
/// ⚠️ 500 ตั้งใจไม่เด้ง — พังเป็นราย endpoint ได้ dialog เต็มจอจะบังหน้าที่ยังใช้ได้
/// ปล่อยให้ ErrorView ในหน้านั้นบอกแทน
///
/// ⚠️ request ที่ 503 มีความหมายเฉพาะของมันเอง (เช่น /line-link/create-code = ยังไม่
/// ตั้งค่า LINE OA) ต้องส่ง extra skipGlobalConnectionDialog: true มาด้วย
@injectable
class ServerUnreachableInterceptor extends Interceptor {
  final ServerUnreachableNotifier _notifier;

  ServerUnreachableInterceptor(this._notifier);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final skipGlobalDialog =
        err.requestOptions.extra['skipGlobalConnectionDialog'] == true;

    if (!skipGlobalDialog) {
      if (err.isConnectionError) {
        // ⚠️ ไม่ await — handler.next() ต้องวิ่งต่อทันที ไม่งั้นหน้าที่รอ response
        // จะแขวนจนกว่าจะถาม OS เสร็จ
        unawaited(_notifyConnectionError());
      } else if (err.isServerMaintenance) {
        _notifier.notifyServerUnreachable(ConnectionErrorKind.maintenance);
      }
    }
    handler.next(err);
  }

  /// ถาม OS ก่อนว่าเน็ตหลุดจริงหรือ server ดับ (ดู resolveConnectionErrorKind)
  Future<void> _notifyConnectionError() async {
    _notifier.notifyServerUnreachable(await resolveConnectionErrorKind());
  }
}
