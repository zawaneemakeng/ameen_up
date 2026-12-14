import 'dart:convert';
import 'dart:io';

import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/nobook_transaction_models.dart';
import 'package:ameenx/features/accounts/domain/repo/nobook_transaction_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

part 'statement_state.dart';

@injectable
class StatementCubit extends Cubit<StatementState> {
  final AccountTransactionRepository _repository;

  /// เพดานช่วงที่ขอได้ — ต้องตรงกับ MAX_STATEMENT_MONTHS ฝั่ง backend
  /// เช็คที่ UI ด้วยเพื่อบอกผู้ใช้ก่อน ไม่ต้องรอ 422 กลับมา
  static const int maxMonths = 12;

  StatementCubit(this._repository) : super(const StatementInitial());

  /// จำนวนเดือนในช่วง (นับรวมทั้งเดือนเริ่มและเดือนสิ้นสุด)
  static int monthSpan({
    required int fromYear,
    required int fromMonth,
    required int toYear,
    required int toMonth,
  }) => (toYear - fromYear) * 12 + (toMonth - fromMonth) + 1;

  /// ขอ PDF จาก backend แล้วเขียนลงไฟล์ชั่วคราวให้ viewer อ่าน
  ///
  /// ⚠️ ขอครั้งเดียวจบ — ไฟล์ที่ได้ถูกใช้ทั้งแสดงใน viewer, เซฟลงเครื่อง และแชร์
  /// (ของเดิมโหลด JSON มาวาดรายการเอง แล้วตอนกด export ต้องยิงขอ PDF อีกรอบ
  /// กลายเป็น 2 request ต่อการดู 1 ครั้ง และมีโอกาสที่ตัวเลขบนจอกับใน PDF
  /// มาจากคนละ snapshot ถ้ามีรายการใหม่เข้ามาคั่นระหว่างสองครั้งนั้น)
  Future<void> load(AccountStatementRequest request) async {
    emit(const StatementLoading());
    try {
      final pdf = await _repository.getStatementPdf(request);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${pdf.filename}');
      await file.writeAsBytes(base64Decode(pdf.pdfBase64));

      emit(StatementLoaded(file));
    } on StepUpTokenInvalidException catch (e) {
      emit(StatementFailure(e.message, needsStepUp: true));
    } on AppException catch (e) {
      emit(StatementFailure(e.message));
    } catch (_) {
      emit(const StatementFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
