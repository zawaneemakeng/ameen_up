import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/features/loan/bloc/loan_promotion_state.dart';
import 'package:ameenx/features/loan/domain/repo/loan_promotion_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:injectable/injectable.dart';

/// โหลด "แนะนำสินเชื่อ" ใช้ตอน LoanContactCubit คืนรายการสัญญาว่าง endpoint นี้เป็น public
@injectable
class LoanPromotionCubit extends Cubit<LoanPromotionState> {
  final LoanPromotionRepository _repository;

  LoanPromotionCubit(this._repository) : super(const LoanPromotionInitial());

  Future<void> load() async {
    emit(const LoanPromotionLoading());
    try {
      final promotions = await _repository.getPromotions();
      emit(LoanPromotionLoaded(promotions));
    } on AppException catch (e) {
      emit(LoanPromotionFailure(e.message));
    } catch (_) {
      emit(const LoanPromotionFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
