import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'connectivity_state.dart';

/// เช็คว่าเครื่องต่อเน็ตอยู่ไหม (ระดับ device) — คนละเรื่องกับ "ต่อ server ได้ไหม" ที่รู้ตอนยิง API เท่านั้น
@lazySingleton
class ConnectivityCubit extends Cubit<ConnectivityState> {
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  ConnectivityCubit(this._connectivity) : super(const ConnectivityUnknown()) {
    _init();
  }

  Future<void> _init() async {
    final initial = await _connectivity.checkConnectivity();
    _emitFromResults(initial);

    _sub = _connectivity.onConnectivityChanged.listen(_emitFromResults);
  }

  void _emitFromResults(List<ConnectivityResult> results) {
    final isOnline = results.any((r) => r != ConnectivityResult.none);

    if (isOnline) {
      final wasOffline = state is ConnectivityOffline;
      emit(ConnectivityOnline(justReconnected: wasOffline));
    } else {
      emit(const ConnectivityOffline());
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
