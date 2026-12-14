import 'package:ameenx/data/models/line_link_models.dart';
import 'package:ameenx/data/services/line_link_service.dart';
import 'package:ameenx/features/setting/domain/repo/line_link_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LineLinkRepository)
class LineLinkRepositoryImpl implements LineLinkRepository {
  final LineLinkService _service;

  LineLinkRepositoryImpl(this._service);

  @override
  Future<LineLinkCode> createCode() => _service.createCode();

  @override
  Future<LineLinkStatus> status() => _service.status();

  @override
  Future<bool> unlink() => _service.unlink();

  @override
  Future<LineLinkClaimResult> claim(String ticket) => _service.claim(ticket);
}
