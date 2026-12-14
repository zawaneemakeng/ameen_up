// เดิมชื่อ announcement_cubit.dart — แก้ตาม backend (2026-08-20)
import 'dart:async';

import 'package:ameenx/data/models/emergency_alert_models.dart';
import 'package:ameenx/features/emergency_alert/domain/repo/emergency_alert_repo.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'emergency_alert_state.dart';

@injectable
class EmergencyAlertCubit extends Cubit<EmergencyAlertState> {
  final EmergencyAlertRepository _repository;
  final List<Timer> _hideTimers = [];

  EmergencyAlertCubit(this._repository) : super(const EmergencyAlertHidden());

  Future<void> load() async {
    _cancelTimers();

    try {
      final items = await _repository.getActive();
      final now = DateTime.now().toUtc();

      final stillActive = items
          .where((item) => item.endAt.toUtc().isAfter(now))
          .toList();

      if (stillActive.isEmpty) {
        emit(const EmergencyAlertHidden());
        return;
      }

      emit(EmergencyAlertVisible(stillActive));
      _scheduleAutoHide(stillActive, now);
    } catch (_) {
      // ประกาศฉุกเฉินไม่ควรทำให้หน้า Home/Welcome พังถ้าโหลดไม่สำเร็จ — เงียบไปเฉยๆ
      emit(const EmergencyAlertHidden());
    }
  }

  void _scheduleAutoHide(List<EmergencyAlertItem> items, DateTime now) {
    for (final item in items) {
      final duration = item.endAt.toUtc().difference(now);
      if (duration.isNegative) continue;

      final timer = Timer(duration, () => _removeExpired(item.id));
      _hideTimers.add(timer);
    }
  }

  void _removeExpired(String id) {
    final current = state;
    if (current is! EmergencyAlertVisible) return;

    final remaining = current.items.where((item) => item.id != id).toList();
    emit(
      remaining.isEmpty
          ? const EmergencyAlertHidden()
          : EmergencyAlertVisible(remaining),
    );
  }

  void _cancelTimers() {
    for (final timer in _hideTimers) {
      timer.cancel();
    }
    _hideTimers.clear();
  }

  void dismiss(String id) => _removeExpired(id);

  @override
  Future<void> close() {
    _cancelTimers();
    return super.close();
  }
}
