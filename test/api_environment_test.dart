// บัญชีทดสอบต้องยิงเข้า staging เท่านั้น — เลขบัตรจริงต้องอยู่ production เสมอ
import 'package:ameenx/core/env/api_environment.dart';
import 'package:ameenx/core/env/env.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prod = 'https://example.test/app/ameenx/api/v1';
const _staging = 'https://example.test/app/ameenx/api-staging/v1';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    dotenv.loadFromString(
      envString:
          'API_BASE_URL=$_prod\n'
          'API_BASE_URL_STAGING=$_staging\n'
          'DEMO_ID_CARDS=9999999999999, 8888888888888\n',
    );
    SharedPreferences.setMockInitialValues({});
    await setUseStagingApi(false);
  });

  test('เลขบัตรบัญชีทดสอบ = staging, เลขบัตรอื่น = production', () {
    expect(Env.isDemoIdCard('9999999999999'), isTrue);
    expect(Env.isDemoIdCard('8888888888888'), isTrue);
    expect(Env.isDemoIdCard('1234567890123'), isFalse);
  });

  test('เลขที่มีขีดคั่นก็ยังจับได้', () {
    expect(Env.isDemoIdCard('9-9999-99999-99-9'), isTrue);
  });

  test('สลับไป staging แล้ว baseUrl เปลี่ยนตาม และสลับกลับได้', () async {
    expect(Env.apiBaseUrl, _prod);

    await setUseStagingApi(true);
    expect(Env.isStagingApi, isTrue);
    expect(Env.apiBaseUrl, _staging);

    await setUseStagingApi(false);
    expect(Env.apiBaseUrl, _prod);
  });

  test('ค่าที่เลือกไว้ถูกจำข้ามการเปิดแอป', () async {
    await setUseStagingApi(true);

    // จำลองเปิดแอปใหม่: ค่าใน memory ถูกรีเซ็ต แต่ prefs ยังอยู่
    Env.useStagingApi(false);
    await restoreApiEnvironment();

    expect(Env.apiBaseUrl, _staging);
  });

  test(
    'ไม่ตั้ง DEMO_ID_CARDS = ปิดการสลับ ทุกเลขบัตรอยู่ production',
    () async {
      dotenv.loadFromString(envString: 'API_BASE_URL=$_prod\n');

      expect(Env.isDemoIdCard('9999999999999'), isFalse);
      expect(Env.apiBaseUrlStaging, _prod); // ไม่ตั้ง = ตกกลับไป production
    },
  );
}
