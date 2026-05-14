import 'package:news_app_clean_architecture_bloc/core/constant/urls.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/models/article.dart';
import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
part 'news_api_service.g.dart';

@RestApi(baseUrl: Urls.newsApiBaseUrl)
abstract class NewsApiService {
  factory NewsApiService(Dio dio) = _NewsApiService;
  @GET('/top-headlines')
  Future<HttpResponse<NewsModel>> getNewsArticles({
    @Query("apiKey") required String apiKey,
    @Query("country") String? country,
    @Query("category") String? category,

    @Query("page") int? page,
    @Query("pageSize") int? pageSize,
  });
}
