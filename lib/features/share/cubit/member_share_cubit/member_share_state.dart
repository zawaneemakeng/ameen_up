part of 'member_share_cubit.dart';

sealed class MemberShareState extends Equatable {
  const MemberShareState();
  @override
  List<Object?> get props => [];
}

class MemberShareInitial extends MemberShareState {
  const MemberShareInitial();
}

class MemberShareLoading extends MemberShareState {
  const MemberShareLoading();
}

class MemberShareLoaded extends MemberShareState {
  final List<MemberShareItem> shares;

  /// ชื่อเจ้าของหุ้น — มาพร้อม /shares/me ไม่ต้องยิงขอชื่อแยก
  final String? memberName;

  /// หุ้นที่ติดค้ำสัญญาที่ยังไม่ปิด แยกตามสัญญา — ว่าง = ไม่ติดค้ำ
  final List<GuaranteeHold> guaranteeHolds;

  const MemberShareLoaded(
    this.shares, {
    this.memberName,
    this.guaranteeHolds = const [],
  });

  @override
  List<Object?> get props => [shares, memberName, guaranteeHolds];
}

class MemberShareFailure extends MemberShareState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const MemberShareFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
