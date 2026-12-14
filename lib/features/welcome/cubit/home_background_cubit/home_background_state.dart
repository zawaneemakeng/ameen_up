// เดิมชื่อ welcome_image_state.dart / WelcomeImageState (2026-08-20)
part of 'home_background_cubit.dart';

sealed class HomeBackgroundState extends Equatable {
  const HomeBackgroundState();
  @override
  List<Object?> get props => [];
}

/// ตอนแรกสุดก่อนเรียก load() หรือกำลังโหลดอยู่ (ยังไม่มีพื้นหลังให้แสดง)
class HomeBackgroundLoading extends HomeBackgroundState {
  const HomeBackgroundLoading();
}

/// มีรูปพื้นหลังที่ admin เลือกเป็น active อยู่ (ถ้ามีมากกว่า 1 รูป เอาแค่รูปแรก)
class HomeBackgroundLoaded extends HomeBackgroundState {
  final HomeBackgroundItem image;
  const HomeBackgroundLoaded(this.image);

  @override
  List<Object?> get props => [image];
}

/// ไม่มีรูป active เลย หรือโหลดไม่สำเร็จ -> ไม่แสดงพื้นหลัง (ใช้สีพื้นหลังปกติของธีมแทน)
class HomeBackgroundHidden extends HomeBackgroundState {
  const HomeBackgroundHidden();
}
