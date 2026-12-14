import 'dart:async';

import 'package:ameenx/core/network/connection_error_kind.dart';
import 'package:injectable/injectable.dart';

/// ส่ง event ผ่าน stream แทนโชว์ dialog ตรงๆ (interceptor ไม่มี BuildContext) ให้ widget บนสุด listen แล้วโชว์ dialog global
@singleton
class ServerUnreachableNotifier {
  final _controller = StreamController<ConnectionErrorKind>.broadcast();

  Stream<ConnectionErrorKind> get onServerUnreachable => _controller.stream;

  void notifyServerUnreachable(ConnectionErrorKind kind) {
    if (!_controller.isClosed) _controller.add(kind);
  }

  void dispose() => _controller.close();
}
