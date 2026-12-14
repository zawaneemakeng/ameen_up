import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/notification_setting_models.dart';
import 'package:ameenx/features/setting/domain/repo/notification_setting_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'notification_setting_state.dart';

@injectable
class NotificationSettingCubit extends Cubit<NotificationSettingState> {
  final NotificationSettingRepository _repository;

  NotificationSettingCubit(this._repository)
    : super(const NotificationSettingLoading());

  Future<void> load() async {
    emit(const NotificationSettingLoading());
    try {
      emit(NotificationSettingLoaded(await _repository.get()));
    } on AppException catch (e) {
      emit(NotificationSettingFailure(e.message));
    } catch (_) {
      emit(
        const NotificationSettingFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'),
      );
    }
  }

  /// สลับสวิตช์แบบ optimistic ถ้ายิงพลาดค่อยย้อนกลับ — ส่งเฉพาะ field ที่เปลี่ยนเสมอ ไม่ส่งทั้งชุด
  Future<void> _toggle(
    UpdateNotificationSettingRequest request,
    NotificationSetting optimistic,
  ) async {
    final current = state;
    if (current is! NotificationSettingLoaded || current.isSaving) return;
    final previous = current.setting;

    emit(NotificationSettingLoaded(optimistic, isSaving: true));
    try {
      emit(NotificationSettingLoaded(await _repository.update(request)));
    } on AppException {
      emit(NotificationSettingLoaded(previous));
    } catch (_) {
      emit(NotificationSettingLoaded(previous));
    }
  }

  Future<void> setPushEnabled(bool value) {
    final s = _current;
    if (s == null) return Future.value();
    return _toggle(
      UpdateNotificationSettingRequest(pushEnabled: value),
      s.copyWith(pushEnabled: value),
    );
  }

  Future<void> setNewsEnabled(bool value) {
    final s = _current;
    if (s == null) return Future.value();
    return _toggle(
      UpdateNotificationSettingRequest(newsEnabled: value),
      s.copyWith(newsEnabled: value),
    );
  }

  Future<void> setAccountEnabled(bool value) {
    final s = _current;
    if (s == null) return Future.value();
    return _toggle(
      UpdateNotificationSettingRequest(accountEnabled: value),
      s.copyWith(accountEnabled: value),
    );
  }

  Future<void> setTermsEnabled(bool value) {
    final s = _current;
    if (s == null) return Future.value();
    return _toggle(
      UpdateNotificationSettingRequest(termsEnabled: value),
      s.copyWith(termsEnabled: value),
    );
  }

  NotificationSetting? get _current {
    final s = state;
    return s is NotificationSettingLoaded ? s.setting : null;
  }
}
