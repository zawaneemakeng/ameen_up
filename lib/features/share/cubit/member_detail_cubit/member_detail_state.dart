part of 'member_detail_cubit.dart';

sealed class MemberDetailState extends Equatable {
  const MemberDetailState();
  @override
  List<Object?> get props => [];
}

class MemberDetailInitial extends MemberDetailState {
  const MemberDetailInitial();
}

class MemberDetailLoading extends MemberDetailState {
  const MemberDetailLoading();
}

class MemberDetailLoaded extends MemberDetailState {
  final MemberDetailResponse detail;
  const MemberDetailLoaded(this.detail);

  @override
  List<Object?> get props => [detail];
}

class MemberDetailFailure extends MemberDetailState {
  final String message;

  /// true = step_up_token หมดอายุ/ไม่ถูกต้อง ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const MemberDetailFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
