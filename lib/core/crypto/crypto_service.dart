import 'dart:convert';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/services.dart' show rootBundle;
import 'package:injectable/injectable.dart';
import 'package:pointycastle/asymmetric/api.dart';

import '../env/env.dart';
import 'encrypted_envelope.dart';

/// โหลด RSA public key, เข้ารหัส request (AES-256 + RSA wrap key) — ต้องตรงกับ core/crypto.py ฝั่ง backend (AES-CBC+PKCS7, RSA-OAEP)
@lazySingleton
class CryptoService {
  RSAPublicKey? _serverPublicKey;

  /// asset ของ key ที่ cache ไว้ — ใช้เทียบว่า Env สลับ prod/staging ไปแล้วหรือยัง
  String? _loadedAsset;

  Future<RSAPublicKey> _loadPublicKey() async {
    // ⚠️ CryptoService เป็น lazySingleton อยู่ข้ามการสลับ prod/staging (เกิดตอน
    //    กรอกเลขบัตรบัญชีทดสอบ) ถ้า cache ไว้เฉยๆ จะยังเข้ารหัสด้วย key ของ prod
    //    ส่งไป staging ซึ่งถอดไม่ออก จึงต้องโหลดใหม่เมื่อ asset เปลี่ยน
    final asset = Env.rsaPublicKeyAsset;
    final cached = _serverPublicKey;
    if (cached != null && _loadedAsset == asset) return cached;

    final pem = await rootBundle.loadString(asset);
    final key = enc.RSAKeyParser().parse(pem) as RSAPublicKey;
    _serverPublicKey = key;
    _loadedAsset = asset;
    return key;
  }

  /// เข้ารหัส payload (Map) -> คืน EncryptedPayload พร้อม aesKey ที่ต้องเก็บไว้ถอดรหัส response
  Future<({EncryptedPayload payload, enc.Key aesKey})> encryptRequest(
    Map<String, dynamic> data,
  ) async {
    final publicKey = await _loadPublicKey();

    final aesKey = enc.Key.fromSecureRandom(32); // AES-256
    final iv = enc.IV.fromSecureRandom(16);

    final aesEncrypter = enc.Encrypter(
      enc.AES(aesKey, mode: enc.AESMode.cbc, padding: 'PKCS7'),
    );
    final jsonBody = jsonEncode(data);
    final encryptedData = aesEncrypter.encrypt(jsonBody, iv: iv);

    final rsaEncrypter = enc.Encrypter(
      enc.RSA(
        publicKey: publicKey,
        encoding: enc.RSAEncoding.OAEP,
        digest: enc.RSADigest.SHA256, // 👈 เพิ่มบรรทัดนี้
      ),
    );
    final encryptedAesKey = rsaEncrypter.encryptBytes(aesKey.bytes);

    return (
      payload: EncryptedPayload(
        encryptedKey: base64Encode(encryptedAesKey.bytes),
        encryptedData: encryptedData.base64,
        iv: iv.base64,
      ),
      aesKey: aesKey,
    );
  }

  /// ถอดรหัส response ด้วย aesKey เดิมที่ใช้ตอน encryptRequest
  Map<String, dynamic> decryptResponse(
    EncryptedResponse response,
    enc.Key aesKey,
  ) {
    final iv = enc.IV.fromBase64(response.iv);
    final aesEncrypter = enc.Encrypter(
      enc.AES(aesKey, mode: enc.AESMode.cbc, padding: 'PKCS7'),
    );
    final decrypted = aesEncrypter.decrypt64(response.data, iv: iv);
    return jsonDecode(decrypted) as Map<String, dynamic>;
  }
}
