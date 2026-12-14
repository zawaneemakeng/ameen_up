part of 'news_detail_cubit.dart';

sealed class NewsDetailState extends Equatable {
  const NewsDetailState();
  @override
  List<Object?> get props => [];
}

class NewsDetailLoading extends NewsDetailState {
  const NewsDetailLoading();
}

class NewsDetailLoaded extends NewsDetailState {
  final NewsDetail detail;
  const NewsDetailLoaded(this.detail);

  @override
  List<Object?> get props => [detail];
}

class NewsDetailFailure extends NewsDetailState {
  final String message;
  const NewsDetailFailure(this.message);

  @override
  List<Object?> get props => [message];
}
