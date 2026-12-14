import 'package:ameenx/data/models/news_models.dart';

abstract class NewsRepository {
  Future<List<NewsListItem>> getList();
  Future<NewsDetail> getDetail(String newsId);
}
