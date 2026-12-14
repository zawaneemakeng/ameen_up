import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/share_dividend_models.dart';
import 'package:ameenx/features/share_dividend/domain/repo/share_dividend_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'share_dividend_state.dart';

@injectable
class ShareDividendCubit extends Cubit<ShareDividendState> {
  final ShareDividendRepository _repository;

  /// จำนวนปีที่โชว์ในหน้าแรก — ที่เหลือดูได้ที่หน้า "แสดงทั้งหมด"
  static const int _recentYearsCount = 10;

  ShareDividendCubit(this._repository) : super(const ShareDividendInitial());

  /// หน้าแรก: โชว์ [_recentYearsCount] ปีล่าสุด
  Future<void> load() async {
    emit(const ShareDividendLoading());
    await _fetch(limit: _recentYearsCount);
  }

  /// หน้า "แสดงทั้งหมด": โชว์ทุกปีที่มี
  Future<void> loadAll() async {
    emit(const ShareDividendLoading());
    await _fetch(limit: null);
  }

  /// ยิง API ครั้งเดียวได้ครบทุกปี
  ///
  /// ⚠️ ของเดิมวนยิงทีละปีสูงสุด 50 ครั้งต่อการเปิดหน้าเดียว และใช้ 404 เป็นทั้ง
  /// "ไม่มีข้อมูล" และ "สัญญาณหยุดลูป" — สมาชิกที่ประวัติขาดช่วงติดกัน 2 ปี
  /// จะเสียประวัติที่เก่ากว่านั้นไปทั้งหมด ตอนนี้ backend ส่งมาครบในครั้งเดียว
  /// และ "ยังไม่ประกาศปันผล" กลับมาเป็น list ว่าง ไม่ใช่ error อีกต่อไป
  Future<void> _fetch({required int? limit}) async {
    try {
      final all = await _repository.getDividends();

      if (all.isEmpty) {
        emit(const ShareDividendEmpty());
        return;
      }

      final capped = limit != null && all.length > limit;
      emit(
        ShareDividendLoaded(
          items: capped ? all.take(limit).toList() : all,
          hasMore: capped,
        ),
      );
    } on StepUpTokenInvalidException catch (e) {
      emit(ShareDividendFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(ShareDividendFailure(e.message));
    } catch (_) {
      emit(const ShareDividendFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
