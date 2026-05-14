import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/database/app_database.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';

class ArticleLocalDataSource {
  final AppDatabase db;

  ArticleLocalDataSource(this.db);

  Future<List<ArticleEntity>> getArticles() {
    return db.articleDao.getAllArticles();
  }

  Future<void> saveArticles(List<ArticleEntity> articles) {
    return db.articleDao.syncArticles(articles);
  }

  Future<void> clearArticles() {
    return db.articleDao.clearArticles();
  }
}
