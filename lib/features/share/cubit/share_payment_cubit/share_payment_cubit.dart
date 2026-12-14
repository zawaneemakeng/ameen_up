import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/features/share/domain/repositories/share_payment_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'share_payment_state.dart';

@injectable
class SharePaymentCubit extends Cubit<SharePaymentState> {
  final SharePaymentRepository _repository;

  SharePaymentCubit(this._repository) : super(const SharePaymentInitial());

  /// [year] ไม่ระบุ -> ใช้ปีปัจจุบัน (ค.ศ.)
  Future<void> load({int? year}) async {
    final targetYear = year ?? DateTime.now().year;
    emit(SharePaymentLoading(targetYear));
    try {
      final result = await _repository.getHistory(targetYear);
      emit(
        SharePaymentLoaded(
          year: result.year,
          items: result.items.where(_hasAmount).toList(),
        ),
      );
    } on StepUpTokenInvalidException catch (e) {
      emit(SharePaymentFailure(targetYear, e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(SharePaymentFailure(targetYear, e.message));
    } catch (_) {
      emit(
        SharePaymentFailure(targetYear, 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'),
      );
    }
  }

  /// งวดที่ยอดเป็น 0.00 (หรือไม่มียอดมาเลย) = แถวปรับปรุงของระบบหลัก ไม่ใช่การชำระจริง
  /// กรองแบบเดียวกับประวัติบัญชีและประวัติชำระสินเชื่อ — ดู AccountTransactionCubit
  ///
  /// ฝั่ง API กรองให้ตั้งแต่ระดับ SQL แล้วเหมือนกัน — ตัวนี้เหลือไว้เป็นตาข่ายกันพลาด
  /// สำหรับเครื่องที่ยังคุยกับ API เวอร์ชันเก่าอยู่ ถ้า deploy ครบแล้วจะลบทิ้งก็ได้
  static bool _hasAmount(SharePaymentItem item) =>
      (item.tmpShareBht ?? 0).abs() >= 0.005;
}
