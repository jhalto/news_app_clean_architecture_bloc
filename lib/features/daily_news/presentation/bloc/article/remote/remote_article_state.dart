import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/models/article.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';

abstract class RemoteArticleState extends Equatable{
  final NewsEntity ? news;
  final DioException ? error;


  const RemoteArticleState({this.news, this.error});

  @override
  List<Object> get props => [news!, error!];
}

class RemoteArticleLoading extends RemoteArticleState{
  const RemoteArticleLoading();
}
class RemoteArticleDone extends RemoteArticleState{
  const RemoteArticleDone(NewsEntity news): super(news: news);
}

class RemoteArticleError extends RemoteArticleState{
  const RemoteArticleError(DioException error): super(error: error);
}