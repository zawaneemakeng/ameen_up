import 'package:ameenx/data/models/member_share_models.dart';
import 'package:ameenx/data/services/member_share_service.dart';
import 'package:ameenx/features/member/domain/repositories/member_share_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: MemberShareRepository)
class MemberShareRepositoryImpl implements MemberShareRepository {
  final MemberShareService _service;

  MemberShareRepositoryImpl(this._service);

  @override
  Future<MemberShareListResponse> getMyShares() => _service.getMyShares();
}
