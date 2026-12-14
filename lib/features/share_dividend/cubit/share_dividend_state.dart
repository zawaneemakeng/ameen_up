part of 'share_dividend_cubit.dart';

sealed class ShareDividendState extends Equatable {
  const ShareDividendState();
  @override
  List<Object?> get props => [];
}

class ShareDividendInitial extends ShareDividendState {
  const ShareDividendInitial();
}

class ShareDividendLoading extends ShareDividendState {
  const ShareDividendLoading();
}

/// [items] เรียงจากปีล่าสุด -> เก่าสุด, [hasMore] = ยังมีปีเก่ากว่านี้ให้ดูที่หน้า "แสดงทั้งหมด"
class ShareDividendLoaded extends ShareDividendState {
  final List<ShareDividendData> items;
  final bool hasMore;

  const ShareDividendLoaded({required this.items, required this.hasMore});

  @override
  List<Object?> get props => [items, hasMore];
}

/// ยังไม่มีข้อมูลปันผลเลย — แยกจาก ShareDividendFailure เพื่อโชว์ empty state ไม่ใช่ error
class ShareDividendEmpty extends ShareDividendState {
  const ShareDividendEmpty();
}

class ShareDividendFailure extends ShareDividendState {
  final String message;

  /// true เมื่อ step_up_token หมดอายุ/ไม่ถูกต้อง -> ต้องกลับไปใส่ PIN ใหม่
  final bool needsStepUp;

  const ShareDividendFailure(this.message, {this.needsStepUp = false});

  @override
  List<Object?> get props => [message, needsStepUp];
}
