part of 'loan_detail_cubit.dart';

sealed class LoanDetailState extends Equatable {
  const LoanDetailState();
  @override
  List<Object?> get props => [];
}

class LoanDetailInitial extends LoanDetailState {
  const LoanDetailInitial();
}

class LoanDetailLoading extends LoanDetailState {
  const LoanDetailLoading();
}

class LoanDetailLoaded extends LoanDetailState {
  final LoanDetailItem item;
  const LoanDetailLoaded(this.item);

  @override
  List<Object?> get props => [item];
}

class LoanDetailFailure extends LoanDetailState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const LoanDetailFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
