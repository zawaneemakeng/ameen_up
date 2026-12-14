import 'package:ameenx/data/models/loan_contact_models.dart';
import 'package:equatable/equatable.dart';

sealed class LoanContactState extends Equatable {
  const LoanContactState();
  @override
  List<Object?> get props => [];
}

class LoanContactInitial extends LoanContactState {
  const LoanContactInitial();
}

class LoanContactLoading extends LoanContactState {
  const LoanContactLoading();
}

class LoanContactLoaded extends LoanContactState {
  final List<LoanContactItem> loans;
  const LoanContactLoaded(this.loans);

  @override
  List<Object?> get props => [loans];
}

class LoanContactFailure extends LoanContactState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const LoanContactFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
