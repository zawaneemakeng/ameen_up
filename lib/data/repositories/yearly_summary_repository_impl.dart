import 'package:ameenx/data/models/yearly_summary_models.dart';
import 'package:ameenx/data/services/yearly_summary_service.dart';
import 'package:ameenx/features/sum/domain/repo/yearly_summary_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: YearlySummaryRepository)
class YearlySummaryRepositoryImpl implements YearlySummaryRepository {
  final YearlySummaryService _service;

  YearlySummaryRepositoryImpl(this._service);

  @override
  Future<YearlySummaryResponse> getSummary({
    required int year,
    required int month,
  }) => _service.getSummary(year: year, month: month);
}
