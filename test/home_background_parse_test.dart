// กัน regression: API ไม่ได้ส่ง display_order มา (ไม่มีทั้งใน schema และคอลัมน์ DB)
// เดิม fromJson เขียน `as int` ตรงๆ → null as int โยน TypeError → cubit ดักด้วย catch (_)
// แล้วซ่อนพื้นหลังเงียบๆ รูปหน้า Welcome จึงไม่เคยขึ้นและไม่มี error ให้เห็น
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ameenx/data/models/home_background_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    dotenv.loadFromString(
      envString: 'API_BASE_URL=https://example.test/app/ameenx/api/v1\n',
    );
  });

  // โครง JSON ก๊อปจาก HomeBackgroundResponseData.model_dump() ของ backend เป๊ะๆ
  Map<String, dynamic> apiResponse() => {
    'items': [
      {
        'id': '11111111-2222-3333-4444-555555555555',
        'image_url': '/static/home-backgrounds/bg1.jpg',
        'name': 'พื้นหลังหลัก',
        'description': null,
        'image_width': 1080,
        'image_height': 1920,
        'tagline_1': null,
        'tagline_2': null,
        'tagline_3': null,
      },
    ],
  };

  test('parse ได้ทั้งที่ API ไม่ส่ง display_order', () {
    final res = HomeBackgroundListResponse.fromJson(apiResponse());
    expect(res.items, hasLength(1));
    expect(res.items.first.displayOrder, 0);
  });

  test('image_url relative ต่อกับ mediaBaseUrl โดยไม่ตัด slug ของสหกรณ์', () {
    final item = HomeBackgroundListResponse.fromJson(apiResponse()).items.first;
    expect(
      item.imageUrl,
      'https://example.test/app/ameenx/static/home-backgrounds/bg1.jpg',
    );
  });

  test('tagline เป็น null ได้ ไม่พัง', () {
    final item = HomeBackgroundListResponse.fromJson(apiResponse()).items.first;
    expect(item.name, 'พื้นหลังหลัก');
    expect(item.description, isNull);
    expect(item.tagline1, isNull);
    expect(item.tagline2, isNull);
    expect(item.tagline3, isNull);
    expect(item.taglines, isEmpty);
  });
}
