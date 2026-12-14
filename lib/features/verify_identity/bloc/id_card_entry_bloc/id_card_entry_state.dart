part of 'id_card_entry_bloc.dart';

sealed class IdCardEntryState extends Equatable {
  const IdCardEntryState();
  @override
  List<Object?> get props => [];
}

class IdCardEntryInitial extends IdCardEntryState {
  const IdCardEntryInitial();
}

class IdCardEntryLoading extends IdCardEntryState {
  const IdCardEntryLoading();
}

class IdCardEntrySuccess extends IdCardEntryState {
  const IdCardEntrySuccess();
}

class IdCardEntryFailure extends IdCardEntryState {
  final String message;
  final bool mustRestartFlow;


  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const IdCardEntryFailure(
    this.message, {
    this.mustRestartFlow = false,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [message, mustRestartFlow, retryAfter];
}
