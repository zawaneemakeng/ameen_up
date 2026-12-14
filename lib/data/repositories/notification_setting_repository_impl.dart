import 'package:ameenx/data/models/notification_setting_models.dart';
import 'package:ameenx/data/services/notification_setting_service.dart';
import 'package:ameenx/features/setting/domain/repo/notification_setting_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: NotificationSettingRepository)
class NotificationSettingRepositoryImpl
    implements NotificationSettingRepository {
  final NotificationSettingService _service;

  NotificationSettingRepositoryImpl(this._service);

  @override
  Future<NotificationSetting> get() => _service.get();

  @override
  Future<NotificationSetting> update(
    UpdateNotificationSettingRequest request,
  ) => _service.update(request);
}
