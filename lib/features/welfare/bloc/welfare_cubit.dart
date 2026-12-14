import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/welfare_models.dart';
import 'package:ameenx/features/welfare/domain/repo/welfare_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'welfare_state.dart';

/// กรองตาม "ปี" อย่างเดียว — ประวัติสวัสดิการผูกกับตัวสมาชิกโดยตรง (mem_id/br_no จาก token)
@injectable
class WelfareCubit extends Cubit<WelfareState> {
  final WelfareRepository _repository;

  WelfareCubit(this._repository) : super(const WelfareInitial());

  /// [year] ไม่ระบุ -> ใช้ปีปัจจุบัน (ค.ศ. — ห้ามบวก 543)
  Future<void> load({int? year}) async {
    final targetYear = year ?? DateTime.now().year;

    emit(WelfareLoading(targetYear));
    try {
      final result = await _repository.getHistory(year: targetYear);
      emit(WelfareLoaded(year: result.year, items: result.items));
    } on StepUpTokenInvalidException catch (e) {
      emit(WelfareFailure(targetYear, e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(WelfareFailure(targetYear, e.message));
    } catch (_) {
      emit(WelfareFailure(targetYear, 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
