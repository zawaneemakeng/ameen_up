part of 'policy_update_cubit.dart';

sealed class PolicyUpdateState extends Equatable {
  const PolicyUpdateState();
  @override
  List<Object?> get props => [];
}

class PolicyUpdateLoading extends PolicyUpdateState {
  const PolicyUpdateLoading();
}

class PolicyUpdateLoaded extends PolicyUpdateState {
  final TermsOfServiceStatusResponse status;
  const PolicyUpdateLoaded(this.status);

  @override
  List<Object?> get props => [status];
}

class PolicyUpdateAccepting extends PolicyUpdateState {
  final TermsOfServiceStatusResponse status;
  const PolicyUpdateAccepting(this.status);

  @override
  List<Object?> get props => [status];
}

class PolicyUpdateAccepted extends PolicyUpdateState {
  const PolicyUpdateAccepted();
}

class PolicyUpdateFailure extends PolicyUpdateState {
  final String message;

  /// true = access_token ใช้ไม่ได้แล้ว -> ต้องกลับไปยืนยันตัวตน/ใส่ PIN ใหม่
  final bool needsReauth;

  const PolicyUpdateFailure(this.message, {this.needsReauth = false});

  @override
  List<Object?> get props => [message, needsReauth];
}
