import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/terms_of_service_models.dart';
import 'package:ameenx/features/verify_identity/domain/repositories/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'policy_acceptance_state.dart';

@injectable
class PolicyAcceptanceCubit extends Cubit<PolicyAcceptanceState> {
  final AuthRepository _authRepository;

  PolicyAcceptanceCubit(this._authRepository)
    : super(const PolicyAcceptanceLoading());

  Future<void> load() async {
    emit(const PolicyAcceptanceLoading());
    try {
      final policy = await _authRepository.getCurrentPolicy();
      emit(PolicyAcceptanceLoaded(policy));
    } on AppException catch (e) {
      emit(PolicyAcceptanceFailure(e.message));
    } catch (_) {
      emit(const PolicyAcceptanceFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  Future<void> accept() async {
    final current = state;
    if (current is! PolicyAcceptanceLoaded) return;

    emit(PolicyAcceptanceAccepting(current.policy));
    try {
      await _authRepository.acceptPolicyPresignup(current.policy.version);
      emit(const PolicyAcceptanceAccepted());
    } on AppException catch (e) {
      emit(PolicyAcceptanceFailure(e.message));
    } catch (_) {
      emit(const PolicyAcceptanceFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
