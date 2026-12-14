import 'package:ameenx/data/models/overview_models.dart';
import 'package:ameenx/data/services/overview_service.dart';
import 'package:ameenx/features/home/domain/repository/overview_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: OverviewRepository)
class OverviewRepositoryImpl implements OverviewRepository {
  final OverviewService _service;

  OverviewRepositoryImpl(this._service);

  @override
  Future<OverviewData> getOverview() => _service.getOverview();
}
