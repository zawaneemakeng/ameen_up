// เดิมชื่อ welcome_repository_impl.dart / WelcomeRepositoryImpl (2026-08-20)
import 'package:ameenx/data/models/home_background_models.dart';
import 'package:ameenx/data/services/home_background_service.dart';
import 'package:ameenx/features/welcome/domain/repo/home_background_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: HomeBackgroundRepository)
class HomeBackgroundRepositoryImpl implements HomeBackgroundRepository {
  final HomeBackgroundService _service;

  HomeBackgroundRepositoryImpl(this._service);

  @override
  Future<List<HomeBackgroundItem>> getActiveImages() => _service.getActive();
}
