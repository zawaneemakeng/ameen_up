part of 'notification_setting_cubit.dart';

sealed class NotificationSettingState extends Equatable {
  const NotificationSettingState();
  @override
  List<Object?> get props => [];
}

class NotificationSettingLoading extends NotificationSettingState {
  const NotificationSettingLoading();
}

class NotificationSettingLoaded extends NotificationSettingState {
  final NotificationSetting setting;

  /// true ระหว่างรอ server ตอบ — ใช้ปิดการกดสวิตช์ซ้ำรัวๆ ระหว่างนั้น
  final bool isSaving;

  const NotificationSettingLoaded(this.setting, {this.isSaving = false});

  @override
  List<Object?> get props => [
    setting.pushEnabled,
    setting.newsEnabled,
    setting.accountEnabled,
    setting.termsEnabled,
    isSaving,
  ];
}

class NotificationSettingFailure extends NotificationSettingState {
  final String message;
  const NotificationSettingFailure(this.message);

  @override
  List<Object?> get props => [message];
}
