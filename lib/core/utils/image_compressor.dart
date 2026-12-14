import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// บีบอัด/ย่อรูปโปรไฟล์ก่อนส่งขึ้น server ป้องกัน 2 ชั้น: pickImage จำกัด maxWidth/maxHeight/quality, แล้ว decode + re-encode JPEG วนลดคุณภาพจนไฟล์เล็กพอ
Future<Uint8List> compressProfileImage(
  String imagePath, {
  int maxDimension = 800,
  int maxBytes =
      1500000, // ~1.5MB ก่อน base64 encode (base64 จะบวมขึ้นอีก ~33%)
}) async {
  final bytes = await File(imagePath).readAsBytes();
  return compute(
    _compressBytes,
    _CompressParams(bytes, maxDimension, maxBytes),
  );
}

class _CompressParams {
  final Uint8List bytes;
  final int maxDimension;
  final int maxBytes;
  _CompressParams(this.bytes, this.maxDimension, this.maxBytes);
}

Uint8List _compressBytes(_CompressParams params) {
  final original = img.decodeImage(params.bytes);
  if (original == null) {
    // decode ไม่ได้ — คืนของเดิมไป ให้ server เป็นคนปฏิเสธเอง (validate อีกชั้นฝั่ง backend)
    return params.bytes;
  }

  // ย่อเฉพาะตอนรูปใหญ่กว่าที่กำหนด (ไม่ upscale รูปเล็กให้ใหญ่ขึ้น)
  final needsResize =
      original.width > params.maxDimension ||
      original.height > params.maxDimension;
  final resized = needsResize
      ? img.copyResize(
          original,
          width: original.width >= original.height ? params.maxDimension : null,
          height: original.height > original.width ? params.maxDimension : null,
        )
      : original;

  // วนลดคุณภาพจนกว่าจะได้ขนาดไฟล์ที่เล็กพอ (หยุดที่คุณภาพ 40 กันภาพแตกเกินไป)
  var quality = 85;
  Uint8List encoded = Uint8List.fromList(
    img.encodeJpg(resized, quality: quality),
  );
  while (encoded.lengthInBytes > params.maxBytes && quality > 40) {
    quality -= 10;
    encoded = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
  }

  return encoded;
}
