part of 'notification_cubit.dart';

sealed class NotificationState extends Equatable {
  const NotificationState();
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

class NotificationLoaded extends NotificationState {
  final List<NotificationItem> items;
  final int unreadCount;

  const NotificationLoaded({required this.items, required this.unreadCount});

  @override
  List<Object?> get props => [items, unreadCount];
}

class NotificationFailure extends NotificationState {
  final String message;

  /// true = access_token ใช้ไม่ได้แล้ว -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsReauth;

  const NotificationFailure(this.message, {this.needsReauth = false});

  @override
  List<Object?> get props => [message, needsReauth];
}
