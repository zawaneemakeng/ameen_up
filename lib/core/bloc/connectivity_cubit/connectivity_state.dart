part of 'connectivity_cubit.dart';

sealed class ConnectivityState extends Equatable {
  const ConnectivityState();
  @override
  List<Object?> get props => [];
}

/// ยังไม่เช็คครั้งแรกเสร็จ (ตอนแอปเพิ่งเปิด) — ไม่โชว์ banner อะไรทั้งนั้น
class ConnectivityUnknown extends ConnectivityState {
  const ConnectivityUnknown();
}

class ConnectivityOffline extends ConnectivityState {
  const ConnectivityOffline();
}

class ConnectivityOnline extends ConnectivityState {
  final bool justReconnected;
  const ConnectivityOnline({this.justReconnected = false});

  @override
  List<Object?> get props => [justReconnected];
}
