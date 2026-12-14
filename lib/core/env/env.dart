import 'package:flutter_dotenv/flutter_dotenv.dart';

/// อ่านค่าจาก .env — ต้อง `await dotenv.load()` ใน main() ก่อนใช้
class Env {
  Env._();

  /// URL ของ production — ค่าปกติที่สมาชิกจริงทุกคนใช้
  static String get apiBaseUrlProduction =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:8000/api/v1';

  /// URL ของ staging — ใช้เฉพาะ "บัญชีทดสอบ" (ดู [isDemoIdCard])
  /// ไม่ตั้งค่าไว้ = ตกกลับไปใช้ production (เท่ากับปิดการสลับ)
  static String get apiBaseUrlStaging =>
      dotenv.env['API_BASE_URL_STAGING'] ?? apiBaseUrlProduction;

  /// ⚠️ ต้องตรงกับ DEMO_ID_CARD ใน .env.staging ฝั่ง server ไม่งั้นแอปสลับไป staging
  /// แต่ server ไม่ยอมข้าม step ถ่ายรูปบัตรให้ (คั่นด้วย ,)
  static Set<String> get demoIdCards => (dotenv.env['DEMO_ID_CARDS'] ?? '')
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toSet();

  /// เลขบัตรนี้เป็นบัญชีทดสอบไหม (ตัดอักขระที่ไม่ใช่ตัวเลขออกให้ก่อน)
  static bool isDemoIdCard(String idCard) =>
      demoIdCards.contains(idCard.replaceAll(RegExp(r'\D'), ''));

  /// ตอนนี้ยิงเข้า staging อยู่ไหม — ตั้งผ่าน [useStagingApi] เท่านั้น
  static bool _useStagingApi = false;
  static bool get isStagingApi => _useStagingApi;

  /// ⚠️ อย่าเรียกตรงๆ — ใช้ setUseStagingApi() ใน core/env/api_environment.dart
  /// เพื่อให้ค่าถูกจำข้ามการเปิดแอปด้วย
  static void useStagingApi(bool value) => _useStagingApi = value;

  /// base URL ที่ทุก request ใช้จริง — BaseUrlInterceptor อ่านใหม่ทุก request
  /// จึงสลับกลางคันได้โดยไม่ต้องสร้าง Dio ใหม่
  static String get apiBaseUrl =>
      _useStagingApi ? apiBaseUrlStaging : apiBaseUrlProduction;

  // ตัดท้าย "/api/v{n}" ออกจาก apiBaseUrl — ที่เหลือ (รวม slug ของสหกรณ์) คือ path ที่
  // nginx วางไว้ คือ /app/ameenx (prod) กับ /app-dev/icorp (staging) ซึ่ง static ถูก proxy
  // ไว้ใต้ตรงนั้น (/app/ameenx/static/ -> container /static/)
  //
  // ⚠️ ห้ามตัด slug ทิ้งไปด้วย (เดิมเป็น r'/(?:[^/]+/)?api/v\d+/?$' ซึ่งตัด) — nginx ใช้ slug
  //    แยกว่าเป็นรูปของสหกรณ์ไหน แต่ละสหกรณ์คนละ container คนละ volume ตัดทิ้งแล้วเหลือ
  //    /app/static/... ซึ่งไม่มี location รองรับ = 404 เป็นหน้า HTML ของ nginx ทุกรูป
  static final RegExp _apiPathSuffix = RegExp(r'/api/v\d+/?$');

  /// ตัวทับ mediaBaseUrl แบบระบุเอง — ตั้งเฉพาะตอน**ยิงตรงเข้า uvicorn ไม่ผ่าน nginx**
  ///
  /// ยิงตรง container: static mount อยู่บน app ตัวนอก = อยู่ที่ `/static/...` ไม่ได้อยู่ใต้
  /// `/<slug>/` (nginx เป็นคนแปลง `/app/<slug>/static/` -> `/static/` ให้) จึงต้องตั้งเป็น
  /// origin เปล่าๆ เช่น `http://192.168.1.180:8000`
  ///
  /// ผ่าน nginx **ห้ามตั้ง** — ปล่อยให้ derive จาก [apiBaseUrl] เพราะค่านี้สลับ
  /// prod/staging ตามบัญชีทดสอบไม่ได้ ตั้งค้างไว้ = รูปของ staging ไปโหลดจาก prod
  static String? get _mediaBaseUrlOverride {
    final v = dotenv.env['MEDIA_BASE_URL']?.trim();
    return (v == null || v.isEmpty) ? null : v.replaceFirst(RegExp(r'/+$'), '');
  }

  // ⚠️ static อยู่ใต้ ROOT_PATH ไม่ใช่ root ของโดเมน — ตัด /app-dev/icorp ทิ้ง = 404
  static String get mediaBaseUrl {
    final override = _mediaBaseUrlOverride;
    if (override != null) return override;

    final uri = Uri.parse(apiBaseUrl);
    final portSuffix =
        uri.hasPort &&
            !((uri.scheme == 'http' && uri.port == 80) ||
                (uri.scheme == 'https' && uri.port == 443))
        ? ':${uri.port}'
        : '';
    final rootPath = uri.path.replaceFirst(_apiPathSuffix, '');
    return '${uri.scheme}://${uri.host}$portSuffix$rootPath';
  }

  /// ต่อ path relative จาก backend เข้ากับ mediaBaseUrl — ถ้าเป็น URL เต็มอยู่แล้วใช้ตรงๆ
  static String resolveMediaUrl(String urlOrPath) {
    if (urlOrPath.startsWith('http://') || urlOrPath.startsWith('https://')) {
      return urlOrPath;
    }
    final path = urlOrPath.startsWith('/') ? urlOrPath : '/$urlOrPath';
    return '$mediaBaseUrl$path';
  }

  /// public key ของ production — ต้องเป็นคู่กับ private key ที่เครื่อง prod ถือไว้
  static String get rsaPublicKeyAssetProduction =>
      dotenv.env['RSA_PUBLIC_KEY_ASSET'] ?? 'assets/keys/ameenx_public.pem';

  /// public key ของ staging (app-dev/icorp) — คนละ keypair กับ prod เพราะคนละ
  /// container คนละ .env ไม่ตั้งค่าไว้ = ใช้ของ prod (เท่ากับปิดการสลับ key)
  static String get rsaPublicKeyAssetStaging =>
      dotenv.env['RSA_PUBLIC_KEY_ASSET_STAGING'] ?? rsaPublicKeyAssetProduction;

  /// key ที่ใช้เข้ารหัสจริง — สลับตาม [apiBaseUrl] เพราะแต่ละเครื่องถอดด้วย private key
  /// ของตัวเอง ยิง payload ที่เข้ารหัสด้วย key ของ prod ไป staging จะถอดไม่ออก (400/500)
  ///
  /// ⚠️ CryptoService cache key ที่ parse แล้วไว้ — มันเทียบ path นี้ทุกครั้งเพื่อ
  ///    โหลดใหม่เมื่อสลับกลางคัน (ดู core/crypto/crypto_service.dart)
  static String get rsaPublicKeyAsset =>
      _useStagingApi ? rsaPublicKeyAssetStaging : rsaPublicKeyAssetProduction;

  static int get connectTimeoutMs =>
      int.tryParse(dotenv.env['CONNECT_TIMEOUT_MS'] ?? '') ?? 15000;

  static int get receiveTimeoutMs =>
      int.tryParse(dotenv.env['RECEIVE_TIMEOUT_MS'] ?? '') ?? 15000;

  static bool get enableLogging =>
      (dotenv.env['ENABLE_LOGGING'] ?? 'false').toLowerCase() == 'true';

}
