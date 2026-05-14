import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'package:news_app_clean_architecture_bloc/core/network/network_info.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/article_local_data_source.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/database/app_database.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/remote/news_api_service.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/repositories/article_repository_impl.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/repositories/article_repository.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/usecases/get_cached_article_use_case.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/presentation/bloc/article/remote/remote_article_bloc.dart';

final sl = GetIt.instance;

Future<void> initializeDependencies() async {
  sl.registerSingleton<Dio>(Dio());

  sl.registerSingleton<Connectivity>(
    Connectivity(),
  );

  sl.registerSingleton<NetworkInfo>(
    NetworkInfo(sl<Connectivity>()),
  );

  sl.registerSingleton<AppDatabase>(
    AppDatabase(),
  );

  sl.registerSingleton<ArticleLocalDataSource>(
    ArticleLocalDataSource(sl<AppDatabase>()),
  );

  sl.registerSingleton<NewsApiService>(
    NewsApiService(sl<Dio>()),
  );

  sl.registerSingleton<ArticleRepository>(
    ArticleRepositoryImpl(
      sl<NewsApiService>(),
      sl<ArticleLocalDataSource>(),
      sl<NetworkInfo>(),
    ),
  );

  sl.registerSingleton<GetArticleUseCase>(
    GetArticleUseCase(sl<ArticleRepository>()),
  );

  sl.registerSingleton<GetCachedArticleUseCase>(
    GetCachedArticleUseCase(sl<ArticleRepository>()),
  );

  sl.registerFactory<RemoteArticleBloc>(
    () => RemoteArticleBloc(
      sl<GetArticleUseCase>(),
      sl<GetCachedArticleUseCase>(),
    ),
  );
}