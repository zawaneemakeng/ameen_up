import 'package:ameenx/core/error/auth_exceptions.dart';
import 'package:ameenx/data/models/news_models.dart';
import 'package:ameenx/features/news/domain/repo/news_repo.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

part 'news_detail_state.dart';

@injectable
class NewsDetailCubit extends Cubit<NewsDetailState> {
  final NewsRepository _repository;

  NewsDetailCubit(this._repository) : super(const NewsDetailLoading());

  Future<void> load(String newsId) async {
    emit(const NewsDetailLoading());
    try {
      final detail = await _repository.getDetail(newsId);
      emit(NewsDetailLoaded(detail));
    } on AppException catch (e) {
      emit(NewsDetailFailure(e.message));
    } catch (_) {
      emit(const NewsDetailFailure('ขออภัย ไม่สามารถใช้งานได้ในขณะนี้'));
    }
  }
}
