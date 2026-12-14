import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/yearly_summary_models.dart';
import 'package:ameenx/features/sum/domain/repo/yearly_summary_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'yearly_summary_state.dart';

@injectable
class YearlySummaryCubit extends Cubit<YearlySummaryState> {
  final YearlySummaryRepository _repository;

  YearlySummaryCubit(this._repository) : super(const YearlySummaryInitial());

  /// [year]/[month] ไม่ระบุ -> ใช้ปี/เดือนปัจจุบัน (ค.ศ.)
  Future<void> load({int? year, int? month}) async {
    final now = DateTime.now();
    final targetYear = year ?? now.year;
    final targetMonth = month ?? now.month;

    emit(YearlySummaryLoading(targetYear, targetMonth));
    try {
      final summary = await _repository.getSummary(
        year: targetYear,
        month: targetMonth,
      );
      emit(YearlySummaryLoaded(summary));
    } on StepUpTokenInvalidException catch (e) {
      emit(
        YearlySummaryFailure(
          targetYear,
          targetMonth,
          e.message,
          needsStepUp: true,
        ),
      );
    } on AppException catch (e) {
      emit(YearlySummaryFailure(targetYear, targetMonth, e.message));
    } catch (_) {
      emit(
        YearlySummaryFailure(
          targetYear,
          targetMonth,
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
        ),
      );
    }
  }

  /// user กดยกเลิกตอนขอ PIN -> โยน error กลับ ไม่วนขอ PIN ซ้ำอัตโนมัติ
  void cancelStepUp(int year, int month) =>
      emit(YearlySummaryFailure(year, month, 'กรุณายืนยันตัวตนเพื่อดูสถิติ'));
}
