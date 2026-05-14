import 'dart:io';

import 'package:dio/dio.dart';
import 'package:news_app_clean_architecture_bloc/core/constant/urls.dart';
import 'package:news_app_clean_architecture_bloc/core/network/network_info.dart';
import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/article_local_data_source.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/remote/news_api_service.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/repositories/article_repository.dart';

class ArticleRepositoryImpl extends ArticleRepository {
  final NewsApiService _newsApiService;
  final ArticleLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  ArticleRepositoryImpl(
    this._newsApiService,
    this._localDataSource,
    this._networkInfo,
  );

  @override
  Future<DataState<NewsEntity>> getNewsArticles() async {
    final hasInternet = await _networkInfo.isConnected;

    // OFFLINE: show cached data first
    if (!hasInternet) {
      final cachedArticles = await _localDataSource.getArticles();

      if (cachedArticles.isNotEmpty) {
        print("cached data show");
        return DataSuccess(
          NewsEntity(
            status: 'cached',
            totalResults: cachedArticles.length,
            articles: cachedArticles,
          ),
        );
      }

      return DataFailed(
        DioException(
          requestOptions: RequestOptions(path: ''),
          error: 'No internet connection and no cached data found',
          type: DioExceptionType.connectionError,
        ),
      );
    }

    // ONLINE: get API data and save to cache
    try {
      final httpResponse = await _newsApiService.getNewsArticles(
        apiKey: Urls.apiKey,
        country: Urls.countryQuery,
      );

      if (httpResponse.response.statusCode == HttpStatus.ok) {
        final news = httpResponse.data;

        await _localDataSource.saveArticles(news.articles);

        return DataSuccess(news);
      }

      return DataFailed(
        DioException(
          requestOptions: httpResponse.response.requestOptions,
          response: httpResponse.response,
          error: httpResponse.response.statusMessage,
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      // ONLINE but API failed: fallback to cache
      final cachedArticles = await _localDataSource.getArticles();

      if (cachedArticles.isNotEmpty) {
        return DataSuccess(
          NewsEntity(
            status: 'cached',
            totalResults: cachedArticles.length,
            articles: cachedArticles,
          ),
        );
      }

      return DataFailed(e);
    }
  }
}