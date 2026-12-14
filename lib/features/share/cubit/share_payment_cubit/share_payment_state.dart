part of 'share_payment_cubit.dart';

sealed class SharePaymentState extends Equatable {
  const SharePaymentState();
  @override
  List<Object?> get props => [];
}

class SharePaymentInitial extends SharePaymentState {
  const SharePaymentInitial();
}

class SharePaymentLoading extends SharePaymentState {
  final int
  year; // เก็บปีที่กำลังโหลดไว้ด้วย กัน UI (dropdown ปี) กระพริบกลับไป
  const SharePaymentLoading(this.year);

  @override
  List<Object?> get props => [year];
}

class SharePaymentLoaded extends SharePaymentState {
  final int year;
  final List<SharePaymentItem> items;
  const SharePaymentLoaded({required this.year, required this.items});

  @override
  List<Object?> get props => [year, items];
}

class SharePaymentFailure extends SharePaymentState {
  final int year;
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const SharePaymentFailure(
    this.year,
    this.message, {
    this.needsStepUp = false,
  });

  @override
  List<Object?> get props => [year, message, needsStepUp];
}
