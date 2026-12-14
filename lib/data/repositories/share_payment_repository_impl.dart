import 'package:ameenx/data/models/share_payment_models.dart';
import 'package:ameenx/data/services/share_payment_service.dart';
import 'package:ameenx/features/share/domain/repositories/share_payment_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SharePaymentRepository)
class SharePaymentRepositoryImpl implements SharePaymentRepository {
  final SharePaymentService _service;

  SharePaymentRepositoryImpl(this._service);

  @override
  Future<ShareHistoryListResponse> getHistory(int year) =>
      _service.getHistory(year);
}
