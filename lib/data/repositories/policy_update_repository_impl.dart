import 'package:ameenx/data/models/terms_of_service_models.dart';
import 'package:ameenx/data/services/terms_of_service_service.dart';
import 'package:ameenx/features/policy_update/domain/repo/policy_update_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PolicyUpdateRepository)
class PolicyUpdateRepositoryImpl implements PolicyUpdateRepository {
  final TermsOfServiceService _service;

  PolicyUpdateRepositoryImpl(this._service);

  @override
  Future<TermsOfServiceStatusResponse> getStatus() => _service.getStatus();

  @override
  Future<void> accept(String version) => _service.acceptCurrent(version);
}
