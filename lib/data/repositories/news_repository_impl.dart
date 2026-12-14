import 'package:ameenx/data/models/news_models.dart';
import 'package:ameenx/data/services/news_service.dart';
import 'package:ameenx/features/news/domain/repo/news_repo.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: NewsRepository)
class NewsRepositoryImpl implements NewsRepository {
  final NewsService _service;

  NewsRepositoryImpl(this._service);

  @override
  Future<List<NewsListItem>> getList() async {
    final response = await _service.getList();
    return response.items;
  }

  @override
  Future<NewsDetail> getDetail(String newsId) => _service.getDetail(newsId);
}
