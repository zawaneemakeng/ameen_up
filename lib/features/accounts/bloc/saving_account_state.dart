part of 'saving_account_cubit.dart';

sealed class SavingAccountState extends Equatable {
  const SavingAccountState();
  @override
  List<Object?> get props => [];
}

class SavingAccountInitial extends SavingAccountState {
  const SavingAccountInitial();
}

class SavingAccountLoading extends SavingAccountState {
  const SavingAccountLoading();
}

class SavingAccountLoaded extends SavingAccountState {
  final List<SavingAccountItem> accounts;
  const SavingAccountLoaded(this.accounts);

  @override
  List<Object?> get props => [accounts];
}

class SavingAccountFailure extends SavingAccountState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const SavingAccountFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
