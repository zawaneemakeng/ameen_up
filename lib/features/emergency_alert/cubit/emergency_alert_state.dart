part of 'emergency_alert_cubit.dart';

sealed class EmergencyAlertState extends Equatable {
  const EmergencyAlertState();
  @override
  List<Object?> get props => [];
}

class EmergencyAlertHidden extends EmergencyAlertState {
  const EmergencyAlertHidden();
}

class EmergencyAlertVisible extends EmergencyAlertState {
  final List<EmergencyAlertItem> items;
  const EmergencyAlertVisible(this.items);

  @override
  List<Object?> get props => [items];
}
