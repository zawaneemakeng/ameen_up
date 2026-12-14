part of 'welfare_promotion_cubit.dart';

sealed class WelfarePromotionState extends Equatable {
  const WelfarePromotionState();
  @override
  List<Object?> get props => [];
}

class WelfarePromotionInitial extends WelfarePromotionState {
  const WelfarePromotionInitial();
}

class WelfarePromotionLoading extends WelfarePromotionState {
  const WelfarePromotionLoading();
}

class WelfarePromotionLoaded extends WelfarePromotionState {
  final List<WelfarePromotionItem> promotions;
  const WelfarePromotionLoaded(this.promotions);

  @override
  List<Object?> get props => [promotions.map((p) => p.id).toList()];
}

class WelfarePromotionFailure extends WelfarePromotionState {
  final String message;
  const WelfarePromotionFailure(this.message);

  @override
  List<Object?> get props => [message];
}
