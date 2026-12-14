import 'package:ameenx/data/models/recent_activity_models.dart';
import 'package:ameenx/data/services/recent_activity_service.dart';
import 'package:ameenx/features/home/domain/repository/recent_activity_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: RecentActivityRepository)
class RecentActivityRepositoryImpl implements RecentActivityRepository {
  final RecentActivityService _service;

  RecentActivityRepositoryImpl(this._service);

  @override
  Future<List<RecentActivityItem>> getRecentActivity({
    int? year,
    int limit = 12,
    int offset = 0,
  }) => _service.getRecentActivity(year: year, limit: limit, offset: offset);
}
