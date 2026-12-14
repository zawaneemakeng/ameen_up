part of 'member_id_entry_bloc.dart';

sealed class MemberIdEntryState extends Equatable {
  const MemberIdEntryState();
  @override
  List<Object?> get props => [];
}

class MemberIdEntryInitial extends MemberIdEntryState {
  const MemberIdEntryInitial();
}

class MemberIdEntryLoading extends MemberIdEntryState {
  const MemberIdEntryLoading();
}

class MemberIdEntrySuccess extends MemberIdEntryState {
  const MemberIdEntrySuccess();
}

class MemberIdEntryFailure extends MemberIdEntryState {
  final String message;

  /// true = id_card_verify_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไป step 1 ใหม่ทั้งหมด
  final bool mustRestartFlow;


  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const MemberIdEntryFailure(
    this.message, {
    this.mustRestartFlow = false,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [message, mustRestartFlow, retryAfter];
}
