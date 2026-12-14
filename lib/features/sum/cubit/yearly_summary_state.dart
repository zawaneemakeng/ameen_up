part of 'yearly_summary_cubit.dart';

sealed class YearlySummaryState extends Equatable {
  const YearlySummaryState();
  @override
  List<Object?> get props => [];
}

class YearlySummaryInitial extends YearlySummaryState {
  const YearlySummaryInitial();
}

class YearlySummaryLoading extends YearlySummaryState {
  final int year;
  final int month; // เก็บปี/เดือนที่กำลังโหลดไว้ด้วย กัน UI (selector) กระพริบ
  const YearlySummaryLoading(this.year, this.month);

  @override
  List<Object?> get props => [year, month];
}

class YearlySummaryLoaded extends YearlySummaryState {
  final YearlySummaryResponse summary;
  const YearlySummaryLoaded(this.summary);

  @override
  List<Object?> get props => [summary];
}

class YearlySummaryFailure extends YearlySummaryState {
  final int year;
  final int month;
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องขอ step-up ใหม่
  final bool needsStepUp;

  const YearlySummaryFailure(
    this.year,
    this.month,
    this.message, {
    this.needsStepUp = false,
  });

  @override
  List<Object?> get props => [year, month, message, needsStepUp];
}
