import 'package:ameenx/data/models/notification_models.dart';
import 'package:ameenx/data/services/notification_service.dart';
import 'package:ameenx/features/noti/domain/repo/notification_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: NotificationRepository)
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationService _service;

  NotificationRepositoryImpl(this._service);

  @override
  Future<NotificationListResponse> getList() => _service.getList();

  @override
  Future<int> markAsRead(String notificationId) =>
      _service.markAsRead(notificationId);

  @override
  Future<void> markAllAsRead() => _service.markAllAsRead();
}
