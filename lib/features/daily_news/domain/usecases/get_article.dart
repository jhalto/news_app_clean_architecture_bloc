import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/repositories/article_repository.dart';

class GetArticleUseCase {
  final ArticleRepository _articleRepository;

  GetArticleUseCase(this._articleRepository);

  Future<DataState<NewsEntity>> call({bool isRefresh = false}) {
    return _articleRepository.getNewsArticles(isRefresh: isRefresh);
  }
}
