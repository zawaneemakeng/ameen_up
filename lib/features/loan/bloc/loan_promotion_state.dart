import 'package:ameenx/data/models/loan_promotion_models.dart';
import 'package:equatable/equatable.dart';

sealed class LoanPromotionState extends Equatable {
  const LoanPromotionState();
  @override
  List<Object?> get props => [];
}

class LoanPromotionInitial extends LoanPromotionState {
  const LoanPromotionInitial();
}

class LoanPromotionLoading extends LoanPromotionState {
  const LoanPromotionLoading();
}

class LoanPromotionLoaded extends LoanPromotionState {
  final List<LoanPromotionItem> promotions;
  const LoanPromotionLoaded(this.promotions);

  @override
  List<Object?> get props => [promotions];
}

class LoanPromotionFailure extends LoanPromotionState {
  final String message;
  const LoanPromotionFailure(this.message);

  @override
  List<Object?> get props => [message];
}
