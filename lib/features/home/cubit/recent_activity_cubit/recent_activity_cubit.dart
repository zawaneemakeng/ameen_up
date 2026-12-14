import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/recent_activity_models.dart';
import 'package:ameenx/features/home/domain/repository/recent_activity_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'recent_activity_state.dart';

@injectable
class RecentActivityCubit extends Cubit<RecentActivityState> {
  final RecentActivityRepository _repository;

  RecentActivityCubit(this._repository) : super(const RecentActivityInitial());

  /// [year] = null -> ไม่กรองปี (หรือใช้ปีเดิมถ้าเคยเลือกไว้) ระบุมา -> กรองเฉพาะปีนั้น
  Future<void> load({int? year}) async {
    final effectiveYear = year ?? _currentYear;

    emit(RecentActivityLoading(year: effectiveYear));
    try {
      final items = await _repository.getRecentActivity(year: effectiveYear);
      emit(
        RecentActivityLoaded(
          items.where(_hasAmount).toList(),
          year: effectiveYear,
        ),
      );
    } on StepUpTokenInvalidException catch (e) {
      emit(
        RecentActivityFailure(
          e.message,
          needsStepUp: true,
          year: effectiveYear,
        ),
      );
    } on AppException catch (e) {
      emit(RecentActivityFailure(e.message, year: effectiveYear));
    } catch (_) {
      emit(
        RecentActivityFailure(
          'ขออภัย ไม่สามารถใช้งานได้ในขณะนี้',
          year: effectiveYear,
        ),
      );
    }
  }

  int? get _currentYear => switch (state) {
    RecentActivityLoading(:final year) => year,
    RecentActivityLoaded(:final year) => year,
    RecentActivityFailure(:final year) => year,
    RecentActivityInitial() => null,
  };

  /// รายการที่ยอดเป็น 0.00 (หรือไม่มียอดมาเลย) ไม่ใช่เงินเข้า-ออกจริง ไม่ต้องโชว์
  /// ทุกหมวดในลิสต์นี้ (บัญชี/สินเชื่อ/หุ้น) เป็นรายการเงินทั้งหมด แถวที่ไม่มียอด
  /// จึงไม่มีอะไรให้ผู้ใช้อ่านเลย — กรองแบบเดียวกับประวัติของแต่ละหน้า
  ///
  /// ฝั่ง API กรองให้ตั้งแต่ระดับ SQL แล้วเหมือนกัน — ตัวนี้เหลือไว้เป็นตาข่ายกันพลาด
  /// สำหรับเครื่องที่ยังคุยกับ API เวอร์ชันเก่าอยู่ ถ้า deploy ครบแล้วจะลบทิ้งก็ได้
  static bool _hasAmount(RecentActivityItem item) =>
      (item.amount ?? 0).abs() >= 0.005;

  /// user กดยกเลิกตอนขอ PIN — ไม่วนขอซ้ำอัตโนมัติ แค่โชว์การ์ด error พร้อมปุ่ม "ลองใหม่"
  void cancelStepUp() => emit(
    RecentActivityFailure(
      'กรุณายืนยันตัวตนเพื่อดูรายการล่าสุด',
      year: _currentYear,
    ),
  );
}
