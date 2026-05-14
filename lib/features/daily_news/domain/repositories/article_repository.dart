import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';

abstract class ArticleRepository {
  Future<DataState<NewsEntity>> getNewsArticles({bool isRefresh = false});
  Future<DataState<NewsEntity>> getCachedNewsArticles();
}