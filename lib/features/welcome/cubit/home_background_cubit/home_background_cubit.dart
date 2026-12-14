// เดิมชื่อ welcome_image_cubit.dart / WelcomeImageCubit (2026-08-20)
import 'package:ameenx/core/storage/in_memory_session.dart';
import 'package:ameenx/data/models/home_background_models.dart';
import 'package:ameenx/features/welcome/domain/repo/home_background_repo.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'home_background_state.dart';

/// โหลดรูปพื้นหลังหน้า Welcome — server เป็น source of truth, แคชไว้กันยิง API ซ้ำ/กันกระพริบ
@injectable
class HomeBackgroundCubit extends Cubit<HomeBackgroundState> {
  final HomeBackgroundRepository _repository;
  final InMemorySession _session;

  HomeBackgroundCubit(this._repository, this._session)
    : super(const HomeBackgroundLoading());

  Future<void> load() async {
    final cached = _session.cachedHomeBackground;

    if (cached != null) {
      // ✅ มีแคชจากเซสชันนี้แล้ว -> โชว์ตรงๆ ทันที ไม่มีจังหวะรอ/กระพริบเลย
      emit(HomeBackgroundLoaded(cached));
      await _fetchAndCache(silent: true); // refresh เงียบๆ เบื้องหลัง
      return;
    }

    emit(const HomeBackgroundLoading());
    await _fetchAndCache(silent: false);
  }

  /// silent=true: ไม่ emit Loading/Hidden ทับของเดิม กันรูปที่โชว์อยู่กระพริบหายโดยไม่จำเป็น
  Future<void> _fetchAndCache({required bool silent}) async {
    try {
      final items = await _repository.getActiveImages();
      if (items.isEmpty) {
        if (!silent) emit(const HomeBackgroundHidden());
        return;
      }
      final image = items.first;
      _session.setCachedHomeBackground(image);
      emit(HomeBackgroundLoaded(image));
    } catch (_) {
      // โหลดรูปพื้นหลังไม่สำเร็จไม่ควรทำให้หน้า Welcome พัง ถ้า silent ปล่อยรูปเดิมไว้เฉยๆ
      if (!silent) emit(const HomeBackgroundHidden());
    }
  }
}
