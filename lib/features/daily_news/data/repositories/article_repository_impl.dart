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

  int _page = 1;
  final int _pageSize = 20;
  bool _hasMore = true;
  bool _isLoading = false;

  @override
  Future<DataState<NewsEntity>> getNewsArticles({
    bool isRefresh = false,
  }) async {
    if (_isLoading) {
      final cached = await _localDataSource.getArticles();

      return DataSuccess(
        NewsEntity(
          status: 'loading',
          totalResults: cached.length,
          articles: cached,
        ),
      );
    }

    _isLoading = true;

    try {
      final isConnected = await _networkInfo.isConnected;

      // Offline: return cached data, do not clear database
      if (!isConnected) {
        final cachedArticles = await _localDataSource.getArticles();

        if (cachedArticles.isNotEmpty) {
          return DataSuccess(
            NewsEntity(
              status: 'offline_cache',
              totalResults: cachedArticles.length,
              articles: cachedArticles,
            ),
          );
        }

        return DataFailed(
          DioException(
            requestOptions: RequestOptions(path: ''),
            error: 'No internet and no cached data',
            type: DioExceptionType.connectionError,
          ),
        );
      }

      // Refresh only resets pagination memory, not database yet
      if (isRefresh) {
        _page = 1;
        _hasMore = true;
      }

      if (!_hasMore && !isRefresh) {
        final cached = await _localDataSource.getArticles();

        return DataSuccess(
          NewsEntity(
            status: 'cached_end',
            totalResults: cached.length,
            articles: cached,
          ),
        );
      }

      final httpResponse = await _newsApiService.getNewsArticles(
        apiKey: Urls.apiKey,
        country: Urls.countryQuery,
        page: _page,
        pageSize: _pageSize,
      );

      if (httpResponse.response.statusCode == HttpStatus.ok) {
        final news = httpResponse.data;

        // Clear old cache only after refresh API success
        if (isRefresh) {
          await _localDataSource.clearArticles();
        }

        if (news.articles.length < _pageSize) {
          _hasMore = false;
        }

        await _localDataSource.saveArticles(news.articles);

        _page++;

        final cached = await _localDataSource.getArticles();

        return DataSuccess(
          NewsEntity(
            status: _hasMore ? 'success' : 'end',
            totalResults: cached.length,
            articles: cached,
          ),
        );
      }

      final cached = await _localDataSource.getArticles();

      if (cached.isNotEmpty) {
        return DataSuccess(
          NewsEntity(
            status: 'cached_fallback',
            totalResults: cached.length,
            articles: cached,
          ),
        );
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
      final cached = await _localDataSource.getArticles();

      if (cached.isNotEmpty) {
        return DataSuccess(
          NewsEntity(
            status: 'cached_fallback',
            totalResults: cached.length,
            articles: cached,
          ),
        );
      }

      return DataFailed(e);
    } finally {
      _isLoading = false;
    }
  }

  @override
  Future<DataState<NewsEntity>> getCachedNewsArticles() async {
    final cachedArticles = await _localDataSource.getArticles();

    return DataSuccess(
      NewsEntity(
        status: cachedArticles.isEmpty ? 'empty_cache' : 'cache_first',
        totalResults: cachedArticles.length,
        articles: cachedArticles,
      ),
    );
  }
}