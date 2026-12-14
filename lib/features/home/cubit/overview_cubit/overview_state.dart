part of 'overview_cubit.dart';

sealed class OverviewState extends Equatable {
  const OverviewState();
  @override
  List<Object?> get props => [];
}

class OverviewInitial extends OverviewState {
  const OverviewInitial();
}

class OverviewLoading extends OverviewState {
  const OverviewLoading();
}

class OverviewLoaded extends OverviewState {
  final OverviewData data;
  const OverviewLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class OverviewFailure extends OverviewState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องขอ step-up ใหม่
  final bool needsStepUp;

  const OverviewFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
