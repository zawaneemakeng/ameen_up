import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import 'package:connectivity_plus/connectivity_plus.dart';

/// third-party dependency ที่ inject เข้า constructor ตรงๆ ไม่ได้ — ต้อง provide ผ่าน @module แบบนี้
@module
abstract class RegisterModule {
  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @lazySingleton
  Connectivity get connectivity => Connectivity();
}
