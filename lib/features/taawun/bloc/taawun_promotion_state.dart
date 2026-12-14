part of 'taawun_promotion_cubit.dart';

sealed class TaawunPromotionState extends Equatable {
  const TaawunPromotionState();
  @override
  List<Object?> get props => [];
}

class TaawunPromotionInitial extends TaawunPromotionState {
  const TaawunPromotionInitial();
}

class TaawunPromotionLoading extends TaawunPromotionState {
  const TaawunPromotionLoading();
}

class TaawunPromotionLoaded extends TaawunPromotionState {
  final List<TaawunPromotionItem> promotions;
  const TaawunPromotionLoaded(this.promotions);

  @override
  List<Object?> get props => [promotions.map((p) => p.id).toList()];
}

class TaawunPromotionFailure extends TaawunPromotionState {
  final String message;
  const TaawunPromotionFailure(this.message);

  @override
  List<Object?> get props => [message];
}
