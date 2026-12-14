import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/welfare_promotion_models.dart';
import 'package:ameenx/features/welfare/domain/repo/welfare_promotion_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'welfare_promotion_state.dart';

@injectable
class WelfarePromotionCubit extends Cubit<WelfarePromotionState> {
  final WelfarePromotionRepository _repository;

  WelfarePromotionCubit(this._repository)
    : super(const WelfarePromotionInitial());

  Future<void> load() async {
    emit(const WelfarePromotionLoading());
    try {
      emit(WelfarePromotionLoaded(await _repository.getPromotions()));
    } on AppException catch (e) {
      emit(WelfarePromotionFailure(e.message));
    } catch (_) {
      emit(const WelfarePromotionFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
