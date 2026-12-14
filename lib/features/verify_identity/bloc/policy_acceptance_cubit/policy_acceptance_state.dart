part of 'policy_acceptance_cubit.dart';

sealed class PolicyAcceptanceState extends Equatable {
  const PolicyAcceptanceState();
  @override
  List<Object?> get props => [];
}

class PolicyAcceptanceLoading extends PolicyAcceptanceState {
  const PolicyAcceptanceLoading();
}

class PolicyAcceptanceLoaded extends PolicyAcceptanceState {
  final TermsOfServiceCurrentResponse policy;
  const PolicyAcceptanceLoaded(this.policy);

  @override
  List<Object?> get props => [policy];
}

class PolicyAcceptanceAccepting extends PolicyAcceptanceState {
  final TermsOfServiceCurrentResponse policy;
  const PolicyAcceptanceAccepting(this.policy);

  @override
  List<Object?> get props => [policy];
}

class PolicyAcceptanceAccepted extends PolicyAcceptanceState {
  const PolicyAcceptanceAccepted();
}

class PolicyAcceptanceFailure extends PolicyAcceptanceState {
  final String message;
  const PolicyAcceptanceFailure(this.message);

  @override
  List<Object?> get props => [message];
}
