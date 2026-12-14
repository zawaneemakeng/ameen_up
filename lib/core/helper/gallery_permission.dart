import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

Future<bool> checkAndRequestGalleryPermission({
  bool skipIfExists = false,
}) async {
  if (!Platform.isAndroid && !Platform.isIOS) return false;

  if (Platform.isAndroid) {
    final sdkInt = (await DeviceInfoPlugin().androidInfo).version.sdkInt;

    if (sdkInt < 29) {
      return await Permission.storage.request().isGranted;
    }
    if (!skipIfExists) {
      return true; // Android 10+ ไม่ต้องขอ permission เพิ่มถ้าไม่เช็ค exists
    }
    if (sdkInt < 33) {
      return await Permission.storage.request().isGranted;
    }
    return await Permission.photos.request().isGranted;
  }

  // iOS
  return skipIfExists
      ? await Permission.photos.request().isGranted
      : await Permission.photosAddOnly.request().isGranted;
}
