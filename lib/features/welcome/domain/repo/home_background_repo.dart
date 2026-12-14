// เดิมชื่อ welcome_repo.dart / WelcomeRepository (2026-08-20)
import 'package:ameenx/data/models/home_background_models.dart';

abstract class HomeBackgroundRepository {
  /// รูปที่ active อยู่ตอนนี้ (server เรียงตาม display_order มาให้แล้ว)
  Future<List<HomeBackgroundItem>> getActiveImages();
}
