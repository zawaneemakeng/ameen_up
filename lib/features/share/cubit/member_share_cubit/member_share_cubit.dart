import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/guarantee_models.dart';
import 'package:ameenx/data/models/member_share_models.dart';
import 'package:ameenx/features/member/domain/repositories/member_share_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'member_share_state.dart';

@injectable
class MemberShareCubit extends Cubit<MemberShareState> {
  final MemberShareRepository _repository;

  MemberShareCubit(this._repository) : super(const MemberShareInitial());

  Future<void> load() async {
    emit(const MemberShareLoading());
    try {
      final result = await _repository.getMyShares();
      emit(
        MemberShareLoaded(
          result.items,
          memberName: result.memberName,
          guaranteeHolds: result.guaranteeHolds,
        ),
      );
    } on StepUpTokenInvalidException catch (e) {
      emit(MemberShareFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(MemberShareFailure(e.message));
    } catch (_) {
      emit(const MemberShareFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
