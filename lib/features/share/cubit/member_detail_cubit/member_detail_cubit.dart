import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/member_models.dart';
import 'package:ameenx/features/member/domain/repositories/member_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'member_detail_state.dart';

@injectable
class MemberDetailCubit extends Cubit<MemberDetailState> {
  final MemberRepository _repository;

  MemberDetailCubit(this._repository) : super(const MemberDetailInitial());

  Future<void> load() async {
    emit(const MemberDetailLoading());
    try {
      final detail = await _repository.getDetail();
      emit(MemberDetailLoaded(detail));
    } on StepUpTokenInvalidException catch (e) {
      emit(MemberDetailFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(MemberDetailFailure(e.message));
    } catch (_) {
      emit(const MemberDetailFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
