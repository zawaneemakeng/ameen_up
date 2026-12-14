import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/overview_models.dart';
import 'package:ameenx/features/home/domain/repository/overview_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'overview_state.dart';

@injectable
class OverviewCubit extends Cubit<OverviewState> {
  final OverviewRepository _repository;

  OverviewCubit(this._repository) : super(const OverviewInitial());

  Future<void> load() async {
    emit(const OverviewLoading());
    try {
      final data = await _repository.getOverview();
      emit(OverviewLoaded(data));
    } on StepUpTokenInvalidException catch (e) {
      emit(OverviewFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(OverviewFailure(e.message));
    } catch (_) {
      emit(const OverviewFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  /// user กดยกเลิกตอนขอ PIN — ไม่วนขอซ้ำอัตโนมัติ แค่โชว์การ์ด error พร้อมปุ่ม "ลองใหม่"
  void cancelStepUp() =>
      emit(const OverviewFailure('กรุณายืนยันตัวตนเพื่อดูภาพรวม'));
}
