// เดิมชื่อ announcement_repo.dart — แก้ตาม backend (2026-08-20)
import 'package:ameenx/data/models/emergency_alert_models.dart';

abstract class EmergencyAlertRepository {
  /// ประกาศฉุกเฉินที่ active อยู่ตอนนี้ (server filter ด้วยเวลาจริงเสมอ)
  Future<List<EmergencyAlertItem>> getActive();
}
