part of 'branch_cubit.dart';

sealed class BranchState extends Equatable {
  const BranchState();
  @override
  List<Object?> get props => [];
}

class BranchInitial extends BranchState {
  const BranchInitial();
}

class BranchLoading extends BranchState {
  const BranchLoading();
}

class BranchLoaded extends BranchState {
  final List<BranchItem> items;
  const BranchLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class BranchFailure extends BranchState {
  final String message;
  const BranchFailure(this.message);

  @override
  List<Object?> get props => [message];
}
