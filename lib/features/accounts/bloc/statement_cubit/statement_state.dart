part of 'statement_cubit.dart';

sealed class StatementState extends Equatable {
  const StatementState();
  @override
  List<Object?> get props => [];
}

/// ยังไม่ได้กดดู — หน้าจอโชว์แค่ตัวเลือกช่วงเดือน
class StatementInitial extends StatementState {
  const StatementInitial();
}

class StatementLoading extends StatementState {
  const StatementLoading();
}

/// ได้ไฟล์ PDF มาแล้ว พร้อมโชว์ใน viewer และเอาไปเซฟ/แชร์ต่อได้ทันที
///
/// เก็บเป็น [File] ไม่ใช่ bytes เพราะ PDFView อ่านจาก path และการเซฟ/แชร์
/// ก็ใช้ไฟล์เดียวกันนี้ — ขอจาก backend ครั้งเดียวใช้ได้ทั้ง 3 อย่าง
class StatementLoaded extends StatementState {
  final File file;

  const StatementLoaded(this.file);

  @override
  List<Object?> get props => [file.path];
}

class StatementFailure extends StatementState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ -> ต้องกลับไปใส่ PIN ใหม่ ไม่ใช่กดลองใหม่เฉยๆ
  final bool needsStepUp;

  const StatementFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
