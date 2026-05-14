import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/core/usecases/usecase.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/repositories/article_repository.dart';

class GetArticleUseCase implements Usecase<DataState<NewsEntity>, void>{
  final ArticleRepository _articleRepository;

  GetArticleUseCase(this._articleRepository);
  @override
  Future<DataState<NewsEntity>> call({params}) {
    return _articleRepository.getNewsArticles();
  }
}