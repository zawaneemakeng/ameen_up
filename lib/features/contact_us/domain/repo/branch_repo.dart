import 'package:ameenx/data/models/branch_models.dart';

abstract class BranchRepository {
  /// รายชื่อสาขาทั้งหมด สำหรับหน้า "ติดต่อเรา"
  Future<List<BranchItem>> getAll();
}
