import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app_clean_architecture_bloc/core/resources/data_state.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/usecases/get_article.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/usecases/get_cached_article_use_case.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/presentation/bloc/article/remote/remote_article_event.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/presentation/bloc/article/remote/remote_article_state.dart';

class RemoteArticleBloc extends Bloc<RemoteArticleEvent, RemoteArticleState> {
  final GetArticleUseCase _getArticleUseCase;
  final GetCachedArticleUseCase _getCachedArticleUseCase;

  RemoteArticleBloc(
    this._getArticleUseCase,
    this._getCachedArticleUseCase,
  ) : super(const RemoteArticleLoading()) {
    on<GetArticles>(_onGetArticles);
    on<LoadMoreArticles>(_onLoadMoreArticles);
  }

  Future<void> _onGetArticles(
    GetArticles event,
    Emitter<RemoteArticleState> emit,
  ) async {
    if (!event.isRefresh) {
      final cachedState = await _getCachedArticleUseCase();

      if (cachedState is DataSuccess &&
          cachedState.data != null &&
          cachedState.data!.articles.isNotEmpty) {
        emit(RemoteArticleDone(cachedState.data!));
      } else {
        emit(const RemoteArticleLoading());
      }
    } else {
      emit(const RemoteArticleLoading());
    }

    final remoteState = await _getArticleUseCase(
      isRefresh: event.isRefresh,
    );

    if (remoteState is DataSuccess && remoteState.data != null) {
      emit(RemoteArticleDone(remoteState.data!));
    }

    if (remoteState is DataFailed && remoteState.error != null) {
      final currentState = state;

      if (currentState is RemoteArticleDone &&
          currentState.news != null &&
          currentState.news!.articles.isNotEmpty) {
        emit(currentState);
      } else {
        emit(RemoteArticleError(remoteState.error!));
      }
    }
  }

  Future<void> _onLoadMoreArticles(
    LoadMoreArticles event,
    Emitter<RemoteArticleState> emit,
  ) async {
    final currentState = state;

    if (currentState is! RemoteArticleDone) return;

    emit(
      RemoteArticleDone(
        currentState.news!,
        isLoadingMore: true,
      ),
    );

    final dataState = await _getArticleUseCase();

    if (dataState is DataSuccess && dataState.data != null) {
      emit(RemoteArticleDone(dataState.data!));
    }

    if (dataState is DataFailed) {
      emit(
        RemoteArticleDone(
          currentState.news!,
          isLoadingMore: false,
        ),
      );
    }
  }
}