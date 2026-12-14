/// Request envelope ที่ยิงไปทุก endpoint ที่เข้ารหัส — ต้อง match กับ `schemas/crypto.py -> EncryptedPayload` ฝั่ง backend เป๊ะ
class EncryptedPayload {
  final String encryptedKey; // AES key เข้ารหัสด้วย RSA public key ของ server (base64)
  final String encryptedData; // payload จริงเข้ารหัสด้วย AES key (base64)
  final String iv; // AES IV (base64)

  const EncryptedPayload({
    required this.encryptedKey,
    required this.encryptedData,
    required this.iv,
  });

  Map<String, dynamic> toJson() => {
        'encrypted_key': encryptedKey,
        'encrypted_data': encryptedData,
        'iv': iv,
      };
}

/// Response envelope จาก server — ต้องตรงกับ `core/crypto.py -> encrypt_response()` field ชื่อ "data" (ไม่ใช่ "encrypted_data" แบบฝั่ง request)
class EncryptedResponse {
  final String data;
  final String iv;

  const EncryptedResponse({required this.data, required this.iv});

  factory EncryptedResponse.fromJson(Map<String, dynamic> json) =>
      EncryptedResponse(
        data: json['data'] as String,
        iv: json['iv'] as String,
      );
}
