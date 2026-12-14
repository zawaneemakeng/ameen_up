import 'package:ameenx/data/models/branch_models.dart';
import 'package:ameenx/data/services/branch_service.dart';
import 'package:ameenx/features/contact_us/domain/repo/branch_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: BranchRepository)
class BranchRepositoryImpl implements BranchRepository {
  final BranchService _service;

  BranchRepositoryImpl(this._service);

  @override
  Future<List<BranchItem>> getAll() => _service.getAll();
}
