part of 'loan_payment_cubit.dart';

sealed class LoanPaymentState extends Equatable {
  const LoanPaymentState();
  @override
  List<Object?> get props => [];
}

class LoanPaymentInitial extends LoanPaymentState {
  const LoanPaymentInitial();
}

class LoanPaymentLoading extends LoanPaymentState {
  final int year; // เก็บปีที่กำลังโหลดไว้ด้วย กัน UI (year selector) กระพริบ
  const LoanPaymentLoading(this.year);

  @override
  List<Object?> get props => [year];
}

class LoanPaymentLoaded extends LoanPaymentState {
  final int year;
  final List<LoanPaymentItem> items;
  const LoanPaymentLoaded({required this.year, required this.items});

  @override
  List<Object?> get props => [year, items];
}

class LoanPaymentFailure extends LoanPaymentState {
  final int year;
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const LoanPaymentFailure(this.year, this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [year, message, needsStepUp];
}
