part of 'welfare_cubit.dart';

sealed class WelfareState extends Equatable {
  const WelfareState();
  @override
  List<Object?> get props => [];
}

class WelfareInitial extends WelfareState {
  const WelfareInitial();
}

class WelfareLoading extends WelfareState {
  final int year; // เก็บปีที่กำลังโหลดไว้ด้วย กัน UI (year selector) กระพริบ
  const WelfareLoading(this.year);

  @override
  List<Object?> get props => [year];
}

class WelfareLoaded extends WelfareState {
  final int year;
  final List<WelfareItem> items;
  const WelfareLoaded({required this.year, required this.items});

  @override
  List<Object?> get props => [year, items];
}

class WelfareFailure extends WelfareState {
  final int year;
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const WelfareFailure(this.year, this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [year, message, needsStepUp];
}
