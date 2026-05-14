import 'dart:io';

import 'package:news_app_clean_architecture_bloc/core/constant/urls.dart';
import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/remote/news_api_service.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/repositories/article_repository.dart';
import 'package:dio/dio.dart';
class ArticleRepositoryImpl extends ArticleRepository {
  final NewsApiService _newsApiService;

  ArticleRepositoryImpl(this._newsApiService);

  @override
  Future<DataState<NewsEntity>> getNewsArticles() async {
    try {
      final httpResponse = await _newsApiService.getNewsArticles(
        apiKey: Urls.apiKey,
        country:Urls.countryQuery
      );

      if (httpResponse.response.statusCode == HttpStatus.ok) {
        return DataSuccess(httpResponse.data);
      } else {
        return DataFailed(
          DioException(
            requestOptions: httpResponse.response.requestOptions,
            response: httpResponse.response,
            error: httpResponse.response.statusMessage,
            type: DioExceptionType.badResponse,
          ),
        );
      }
    } on DioException catch (e) {
      return DataFailed(e);
    }
  }
}