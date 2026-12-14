part of 'nobook_transaction_cubit.dart';

sealed class AccountTransactionState extends Equatable {
  const AccountTransactionState();
  @override
  List<Object?> get props => [];
}

class AccountTransactionInitial extends AccountTransactionState {
  const AccountTransactionInitial();
}

class AccountTransactionLoading extends AccountTransactionState {
  final int year;
  final int month; // เก็บปี/เดือนที่กำลังโหลดไว้ด้วย กัน UI (dropdown) กระพริบ
  const AccountTransactionLoading(this.year, this.month);

  @override
  List<Object?> get props => [year, month];
}

class AccountTransactionLoaded extends AccountTransactionState {
  final int year;
  final int month;
  final List<AccountTransactionItem> items;
  const AccountTransactionLoaded({
    required this.year,
    required this.month,
    required this.items,
  });

  @override
  List<Object?> get props => [year, month, items];
}

class AccountTransactionFailure extends AccountTransactionState {
  final int year;
  final int month;
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const AccountTransactionFailure(
    this.year,
    this.month,
    this.message, {
    this.needsStepUp = false,
  });

  @override
  List<Object?> get props => [year, month, message, needsStepUp];
}
