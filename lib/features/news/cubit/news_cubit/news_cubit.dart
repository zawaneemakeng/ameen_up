import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/news_models.dart';
import 'package:ameenx/features/news/domain/repo/news_repo.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'news_state.dart';

@injectable
class NewsListCubit extends Cubit<NewsListState> {
  final NewsRepository _repository;

  NewsListCubit(this._repository) : super(const NewsListInitial());

  Future<void> load() async {
    emit(const NewsListLoading());
    try {
      final items = await _repository.getList();
      emit(NewsListLoaded(items));
    } on AppException catch (e) {
      emit(NewsListFailure(e.message));
    } catch (_) {
      emit(const NewsListFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
