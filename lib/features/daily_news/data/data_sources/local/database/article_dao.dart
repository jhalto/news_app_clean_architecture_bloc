import 'package:drift/drift.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/database/app_database.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/domain/entities/article_entity.dart';

class ArticleDao extends DatabaseAccessor<AppDatabase> {
  ArticleDao(AppDatabase db) : super(db);

  Future<void> insertArticles(List<ArticlesTableCompanion> articles) async {
    await batch((batch) {
      batch.insertAll(
        attachedDatabase.articlesTable,
        articles,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<ArticleEntity>> getAllArticles() async {
    final rows = await select(attachedDatabase.articlesTable).get();

    return rows.map((e) {
      return ArticleEntity(
        source: SourceEntity(
          id: e.sourceId,
          name: e.sourceName,
        ),
        author: e.author,
        title: e.title,
        description: e.description,
        url: e.url,
        urlToImage: e.urlToImage,
        publishedAt: e.publishedAt,
        content: e.content,
      );
    }).toList();
  }

  Future<void> clearArticles() {
    return delete(attachedDatabase.articlesTable).go();
  }

  Future<void> syncArticles(List<ArticleEntity> articles) async {
    await clearArticles();

    final companions = articles.map((e) {
      return ArticlesTableCompanion.insert(
        sourceId: Value(e.source.id),
        sourceName: e.source.name,
        author: Value(e.author),
        title: e.title,
        description: Value(e.description),
        url: e.url,
        urlToImage: Value(e.urlToImage),
        publishedAt: Value(e.publishedAt),
        content: Value(e.content),
      );
    }).toList();

    await insertArticles(companions);
  }
}