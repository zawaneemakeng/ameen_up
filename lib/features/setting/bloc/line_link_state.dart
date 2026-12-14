part of 'line_link_cubit.dart';

sealed class LineLinkState extends Equatable {
  const LineLinkState();
  @override
  List<Object?> get props => [];
}

class LineLinkLoading extends LineLinkState {
  const LineLinkLoading();
}

/// [retryable] false = กดลองใหม่ไปก็ไม่หาย (เช่น server ยังไม่ได้ตั้งค่า LINE)
class LineLinkFailure extends LineLinkState {
  final String message;
  final bool retryable;

  const LineLinkFailure(this.message, {this.retryable = true});

  @override
  List<Object?> get props => [message, retryable];
}

class LineLinkLoaded extends LineLinkState {
  final LineLinkStatus status;

  /// null = ไม่มีรหัสที่ยังใช้ได้ — ไม่เก็บลงเครื่อง ขออ่านจาก server ทุกครั้ง
  /// (มาจาก pending_code ของ /line-link/status หรือจาก createCode() ในรอบนี้)
  final LineLinkCode? code;

  /// true ระหว่างรอ server ตอบ — ใช้ปิดปุ่มกันกดซ้ำ
  final bool isBusy;

  /// error หลังโหลดสำเร็จแล้ว — โชว์เป็น snackbar ไม่ทับทั้งหน้า
  final String? actionError;

  /// ⚠️ ห้ามเอาออก — ไม่มีตัวนี้ error ข้อความเดิมซ้ำสองครั้งจะได้ state ที่ == กัน
  /// bloc จึงไม่ emit แล้ว snackbar ขึ้นแค่ครั้งเดียว (กดปุ่มแล้วเหมือนไม่มีอะไรเกิดขึ้น)
  final int errorNonce;

  const LineLinkLoaded(
    this.status, {
    this.code,
    this.isBusy = false,
    this.actionError,
    this.errorNonce = 0,
  });

  LineLinkLoaded copyWith({
    LineLinkStatus? status,
    LineLinkCode? code,
    bool clearCode = false,
    bool? isBusy,
    String? actionError,
  }) {
    return LineLinkLoaded(
      status ?? this.status,
      code: clearCode ? null : (code ?? this.code),
      isBusy: isBusy ?? this.isBusy,
      actionError: actionError,
      errorNonce: actionError == null ? errorNonce : errorNonce + 1,
    );
  }

  @override
  List<Object?> get props => [
    status.linked,
    status.status,
    status.linkedAt,
    status.hasPendingCode,
    status.lineDisplayName,
    code?.code,
    isBusy,
    actionError,
    errorNonce,
  ];
}
