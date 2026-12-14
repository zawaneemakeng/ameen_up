part of 'news_cubit.dart';

sealed class NewsListState extends Equatable {
  const NewsListState();
  @override
  List<Object?> get props => [];
}

class NewsListInitial extends NewsListState {
  const NewsListInitial();
}

class NewsListLoading extends NewsListState {
  const NewsListLoading();
}

class NewsListLoaded extends NewsListState {
  final List<NewsListItem> items;
  const NewsListLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class NewsListFailure extends NewsListState {
  final String message;
  const NewsListFailure(this.message);

  @override
  List<Object?> get props => [message];
}
