import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/presentation/bloc/article/remote/remote_article_state.dart';

class RemoteArticleBloc extends Bloc<RemoteArticleEvent, RemoteArticleState> {
  final GetArticleUseCase _getArticleUseCase;

  RemoteArticleBloc(this._getArticleUseCase)
    : super(const RemoteArticleLoading()) {
    on<GetArticles>(onGetArticles);
  }

  void onGetArticles(
    GetArticles event,
    Emitter<RemoteArticleState> emit,
  ) async {
    emit(const RemoteArticleLoading());
    final dataState = await _getArticleUseCase();

    if (dataState is DataSuccess && dataState.data != null) {
      print(dataState.data);
      emit(RemoteArticleDone(dataState.data!));
    }
    if (dataState is DataFailed && dataState.error != null) {
      print(dataState.error);
      emit(RemoteArticleError(dataState.error!));
    }
  }
}
