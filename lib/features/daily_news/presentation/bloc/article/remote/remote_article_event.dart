abstract class RemoteArticleEvent {
  const RemoteArticleEvent();
}

class GetArticles extends RemoteArticleEvent {
  final bool isRefresh;

  const GetArticles({
    this.isRefresh = false,
  });
}

class LoadMoreArticles extends RemoteArticleEvent {
  const LoadMoreArticles();
}