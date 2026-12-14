import 'package:ameenx/features/member/domain/repositories/member_repository.dart';
import 'package:injectable/injectable.dart';

import '../models/member_models.dart';
import '../services/member_service.dart';

@LazySingleton(as: MemberRepository)
class MemberRepositoryImpl implements MemberRepository {
  final MemberService _service;

  MemberRepositoryImpl(this._service);

  @override
  Future<MemberBasicResponse> getBasic() => _service.getBasic();

  @override
  Future<MemberDetailResponse> getDetail() => _service.getDetail();
}
