part of 'recent_activity_cubit.dart';

sealed class RecentActivityState extends Equatable {
  const RecentActivityState();
  @override
  List<Object?> get props => [];
}

class RecentActivityInitial extends RecentActivityState {
  const RecentActivityInitial();
}

class RecentActivityLoading extends RecentActivityState {
  /// ปีที่กำลังโหลดอยู่ (null = ไม่กรองปี) — ให้ UI รู้ว่ากำลังโหลดของปีไหน
  final int? year;
  const RecentActivityLoading({this.year});

  @override
  List<Object?> get props => [year];
}

class RecentActivityLoaded extends RecentActivityState {
  final List<RecentActivityItem> items;

  /// ปีที่ใช้กรองตอนโหลดครั้งนี้ (null = ไม่กรองปี)
  final int? year;

  const RecentActivityLoaded(this.items, {this.year});

  @override
  List<Object?> get props => [items, year];
}

class RecentActivityFailure extends RecentActivityState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องขอ step-up ใหม่
  final bool needsStepUp;

  /// ปีที่กำลังกรองอยู่ตอนเกิด error (null = ไม่กรองปี) — เก็บไว้ retry ด้วยปีเดิม
  final int? year;

  const RecentActivityFailure(
    this.message, {
    this.needsStepUp = false,
    this.year,
  });

  @override
  List<Object?> get props => [message, needsStepUp, year];
}
