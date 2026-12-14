import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/taawun_promotion_models.dart';
import 'package:ameenx/features/taawun/domain/repo/taawun_promotion_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'taawun_promotion_state.dart';

@injectable
class TaawunPromotionCubit extends Cubit<TaawunPromotionState> {
  final TaawunPromotionRepository _repository;

  TaawunPromotionCubit(this._repository)
    : super(const TaawunPromotionInitial());

  Future<void> load() async {
    if (isClosed || state is TaawunPromotionLoading) return;
    emit(const TaawunPromotionLoading());
    try {
      final promotions = await _repository.getPromotions();
      if (!isClosed) emit(TaawunPromotionLoaded(promotions));
    } on AppException catch (e) {
      if (!isClosed) emit(TaawunPromotionFailure(e.message));
    } catch (_) {
      if (!isClosed) {
        emit(const TaawunPromotionFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
      }
    }
  }
}
