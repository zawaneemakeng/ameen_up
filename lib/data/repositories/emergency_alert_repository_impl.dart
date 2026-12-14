// เดิมชื่อ announcement_repository_impl.dart — แก้ตาม backend (2026-08-20)
import 'package:ameenx/data/models/emergency_alert_models.dart';
import 'package:ameenx/data/services/emergency_alert_service.dart';
import 'package:ameenx/features/emergency_alert/domain/repo/emergency_alert_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: EmergencyAlertRepository)
class EmergencyAlertRepositoryImpl implements EmergencyAlertRepository {
  final EmergencyAlertService _service;

  EmergencyAlertRepositoryImpl(this._service);

  @override
  Future<List<EmergencyAlertItem>> getActive() => _service.getActive();
}
