import 'package:ameenx/data/models/welfare_models.dart';
import 'package:ameenx/data/services/welfare_service.dart';
import 'package:ameenx/features/welfare/domain/repo/welfare_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: WelfareRepository)
class WelfareRepositoryImpl implements WelfareRepository {
  final WelfareService _service;

  WelfareRepositoryImpl(this._service);

  @override
  Future<WelfareHistoryListResponse> getHistory({required int year}) =>
      _service.getHistory(year: year);
}
