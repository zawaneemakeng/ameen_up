import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/line_link_models.dart';
import 'package:ameenx/features/setting/domain/repo/line_link_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'line_link_state.dart';

@injectable
class LineLinkCubit extends Cubit<LineLinkState> {
  final LineLinkRepository _repository;

  LineLinkCubit(this._repository) : super(const LineLinkLoading());

  /// รหัสที่ยังไม่หมดอายุมากับ status ด้วย — เข้าหน้านี้ใหม่จึงได้ใบเดิมต่อ ไม่ต้องขอใหม่
  /// (คนที่ต้องไปกดเพิ่มเพื่อนก่อนจะได้กลับมาก๊อบรหัสเดิมไปวางในแชท)
  LineLinkLoaded _loaded(LineLinkStatus status) =>
      LineLinkLoaded(status, code: status.pendingCode);

  Future<void> load() async {
    emit(const LineLinkLoading());
    try {
      emit(_loaded(await _repository.status()));
    } on LineNotConfiguredException catch (e) {
      emit(LineLinkFailure(e.message, retryable: false));
    } on AppException catch (e) {
      emit(LineLinkFailure(e.message));
    } catch (_) {
      emit(const LineLinkFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }

  /// เช็คสถานะใหม่ตอนแอปกลับมา foreground หลังไปกดส่งใน LINE
  ///
  /// ⚠️ ห้าม emit Loading (ทั้งหน้าจะกระพริบทุกครั้งที่สลับแอป) และห้ามเปลี่ยนเป็น
  /// Failure ถ้าเน็ตหลุด — ค้างสถานะเดิมไว้เงียบๆ ดีกว่า
  Future<void> refreshSilently() async {
    final current = state;
    if (current is! LineLinkLoaded || current.isBusy) return;

    try {
      final status = await _repository.status();
      if (isClosed) return;
      emit(
        current.copyWith(
          status: status,
          // ผูกแล้วรหัสหมดหน้าที่ ไม่ให้ค้างบนจอ
          clearCode: status.linked,
          // ไม่ทับใบที่อยู่บนจอ (ผู้ใช้อาจกำลังก๊อบอยู่) แต่ถ้าจอยังไม่มีก็รับของ server มาโชว์
          code: current.code ?? status.pendingCode,
        ),
      );
    } catch (_) {
      // เงียบโดยตั้งใจ — ผู้ใช้ไม่ได้กดอะไร ไม่ควรมี error เด้งมา
    }
  }

  Future<void> createCode() async {
    final current = state;
    if (current is! LineLinkLoaded || current.isBusy) return;

    emit(current.copyWith(isBusy: true));
    try {
      final code = await _repository.createCode();
      if (isClosed) return;
      emit(current.copyWith(code: code, isBusy: false));
    } on AppException catch (e) {
      if (isClosed) return;
      emit(current.copyWith(isBusy: false, actionError: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isBusy: false,
          actionError: 'ขอรหัสไม่สำเร็จ กรุณาลองใหม่',
        ),
      );
    }
  }

  Future<void> unlink() async {
    final current = state;
    if (current is! LineLinkLoaded || current.isBusy) return;

    emit(current.copyWith(isBusy: true));
    try {
      await _repository.unlink();
      if (isClosed) return;
      // อ่านสถานะจริงกลับมา ไม่เดาเอง — เผื่อมีเครื่องอื่นแก้พร้อมกัน
      emit(_loaded(await _repository.status()));
    } on AppException catch (e) {
      if (isClosed) return;
      emit(current.copyWith(isBusy: false, actionError: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(
        current.copyWith(
          isBusy: false,
          actionError: 'ยกเลิกการเชื่อมต่อไม่สำเร็จ กรุณาลองใหม่',
        ),
      );
    }
  }
}
