part of 'member_cubit.dart';

@injectable
class MemberBasicCubit extends Cubit<MemberBasicState> {
  final MemberRepository _repository;

  MemberBasicCubit(this._repository) : super(const MemberBasicInitial());

  Future<void> load() async {
    emit(const MemberBasicLoading());
    try {
      final member = await _repository.getBasic();
      emit(MemberBasicLoaded(member));
    } on AppException catch (e) {
      emit(MemberBasicFailure(e.message));
    } catch (_) {
      emit(const MemberBasicFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
