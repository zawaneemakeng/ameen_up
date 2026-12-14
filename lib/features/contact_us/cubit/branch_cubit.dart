import 'package:ameenx/data/models/branch_models.dart';
import 'package:ameenx/features/contact_us/domain/repo/branch_repo.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'branch_state.dart';

@injectable
class BranchCubit extends Cubit<BranchState> {
  final BranchRepository _repository;

  BranchCubit(this._repository) : super(const BranchInitial());

  Future<void> load() async {
    emit(const BranchLoading());
    try {
      final items = await _repository.getAll();
      emit(BranchLoaded(items));
    } catch (_) {
      emit(
        const BranchFailure('ไม่สามารถโหลดข้อมูลสาขาได้ กรุณาลองใหม่อีกครั้ง'),
      );
    }
  }
}
