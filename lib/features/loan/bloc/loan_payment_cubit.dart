import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/loan_payment_models.dart';
import 'package:ameenx/features/loan/domain/repo/loan_payment_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'loan_payment_state.dart';

/// ไม่เก็บ lcontId ไว้ใน state ผู้เรียกส่งเข้ามาทุกครั้งที่ load() กรองตามปีอย่างเดียว (ไม่มีเดือน)
@injectable
class LoanPaymentCubit extends Cubit<LoanPaymentState> {
  final LoanPaymentRepository _repository;

  LoanPaymentCubit(this._repository) : super(const LoanPaymentInitial());

  /// [year] ไม่ระบุ -> ใช้ปีปัจจุบัน (ค.ศ.) ห้ามบวก 543
  Future<void> load({required String lcontId, int? year}) async {
    final targetYear = year ?? DateTime.now().year;

    emit(LoanPaymentLoading(targetYear));
    try {
      final result = await _repository.getHistory(
        lcontId: lcontId,
        year: targetYear,
      );
      emit(
        LoanPaymentLoaded(
          year: result.year,
          items: result.items.where(_hasAmount).toList(),
        ),
      );
    } on StepUpTokenInvalidException catch (e) {
      emit(LoanPaymentFailure(targetYear, e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(LoanPaymentFailure(targetYear, e.message));
    } catch (_) {
      emit(LoanPaymentFailure(targetYear, 'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  /// งวดยอด 0.00 = แถวปรับปรุงของระบบหลัก ไม่ใช่การชำระจริง — กรองที่นี่ไม่ใช่ตอนวาด
  /// ลิสต์ เพื่อให้จอ "ยังไม่มีรายการ" ขึ้นถูกตอนที่ทั้งปีมีแต่แถว 0.00
  /// (เทียบ 0.005 ไม่ใช่ 0 เป๊ะ เพราะ double จาก JSON อาจเหลือเศษจิ๋วๆ)
  ///
  /// API กรองให้ตั้งแต่ SQL แล้ว ตัวนี้เป็นตาข่ายกันเครื่องที่ยังคุย API เก่า
  static bool _hasAmount(LoanPaymentItem item) =>
      (item.sumSal ?? 0).abs() >= 0.005;
}
