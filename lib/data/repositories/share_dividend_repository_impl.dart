import 'package:ameenx/data/models/share_dividend_models.dart';
import 'package:ameenx/data/services/share_dividend_service.dart';
import 'package:ameenx/features/share_dividend/domain/repo/share_dividend_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: ShareDividendRepository)
class ShareDividendRepositoryImpl implements ShareDividendRepository {
  final ShareDividendService _service;

  ShareDividendRepositoryImpl(this._service);

  @override
  Future<ShareDividendData> getDividend({int? year}) =>
      _service.getDividend(year: year);

  @override
  Future<List<ShareDividendData>> getDividends() => _service.getDividends();
}
