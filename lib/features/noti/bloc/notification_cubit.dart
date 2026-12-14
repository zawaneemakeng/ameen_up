import 'dart:async';

import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/core/notifications/push_notification_service.dart';
import 'package:ameenx/data/models/notification_models.dart';
import 'package:ameenx/features/noti/domain/repo/notification_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'notification_state.dart';

@injectable
class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository _repository;

  StreamSubscription? _pushSubscription;

  NotificationCubit(this._repository, PushNotificationService push)
    : super(const NotificationInitial()) {
    // มี push เข้ามาตอนแอปเปิดอยู่ -> โหลดกล่อง/badge ใหม่ทันที ไม่ต้องรอ pull-to-refresh
    _pushSubscription = push.onForegroundMessage.listen((_) => load());
  }

  @override
  Future<void> close() {
    _pushSubscription?.cancel();
    return super.close();
  }

  Future<void> load() async {
    emit(const NotificationLoading());
    try {
      final result = await _repository.getList();
      emit(
        NotificationLoaded(
          items: result.items,
          unreadCount: result.unreadCount,
        ),
      );
    } on AccessTokenInvalidException catch (e) {
      emit(NotificationFailure(e.message, needsReauth: true));
    } on AppException catch (e) {
      emit(NotificationFailure(e.message));
    } catch (_) {
      emit(const NotificationFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  /// กดอ่าน 1 รายการ — อัปเดต state แบบ optimistic ก่อน แล้วค่อยยิง backend ตาม ถ้าพลาดโหลดใหม่ทั้งหน้า
  Future<void> markAsRead(String notificationId) async {
    final current = state;
    if (current is! NotificationLoaded) return;

    final target = current.items
        .where((n) => n.id == notificationId)
        .firstOrNull;
    if (target == null || target.isRead) return; // อ่านแล้วไม่ต้องยิงซ้ำ

    emit(
      NotificationLoaded(
        items: [
          for (final n in current.items)
            n.id == notificationId ? n.copyWith(readAt: DateTime.now()) : n,
        ],
        unreadCount: (current.unreadCount - 1).clamp(0, current.unreadCount),
      ),
    );

    try {
      final unread = await _repository.markAsRead(notificationId);
      final latest = state;
      if (latest is NotificationLoaded) {
        // sync ยอดจริงจาก backend (เผื่อมีเครื่องอื่นกดอ่านไปพร้อมกัน)
        emit(NotificationLoaded(items: latest.items, unreadCount: unread));
      }
    } on AppException {
      await load(); // ย้อน optimistic update ด้วยข้อมูลจริง
    }
  }

  Future<void> markAllAsRead() async {
    final current = state;
    if (current is! NotificationLoaded || current.unreadCount == 0) return;

    final now = DateTime.now();
    emit(
      NotificationLoaded(
        items: [
          for (final n in current.items) n.isRead ? n : n.copyWith(readAt: now),
        ],
        unreadCount: 0,
      ),
    );

    try {
      await _repository.markAllAsRead();
    } on AppException {
      await load();
    }
  }
}
