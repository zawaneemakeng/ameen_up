part of 'birth_phone_entry_bloc.dart';

sealed class BirthPhoneEntryState extends Equatable {
  const BirthPhoneEntryState();
  @override
  List<Object?> get props => [];
}

class BirthPhoneEntryInitial extends BirthPhoneEntryState {
  const BirthPhoneEntryInitial();
}

class BirthPhoneEntryLoading extends BirthPhoneEntryState {
  const BirthPhoneEntryLoading();
}

class BirthPhoneEntrySuccess extends BirthPhoneEntryState {
  /// true = ข้าม step ถ่ายรูปบัตร ไปหน้า OTP เลย (บัญชี demo ของทีมตรวจแอป)
  final bool skipIdCardPhoto;

  const BirthPhoneEntrySuccess({this.skipIdCardPhoto = false});

  @override
  List<Object?> get props => [skipIdCardPhoto];
}

class BirthPhoneEntryFailure extends BirthPhoneEntryState {
  final String message;
  final bool mustRestartFlow;
  final bool contactStaffRequired;

  /// มีค่า = ติด rate limit ให้หน้าจอนับถอยหลังแล้วปิดปุ่มไว้จนครบ (ไม่ใช่การกรอกผิด)
  final Duration? retryAfter;

  const BirthPhoneEntryFailure(
    this.message, {
    this.mustRestartFlow = false,
    this.contactStaffRequired = false,
    this.retryAfter,
  });

  @override
  List<Object?> get props => [
    message,
    mustRestartFlow,
    contactStaffRequired,
    retryAfter,
  ];
}
