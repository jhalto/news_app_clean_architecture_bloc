import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/database/article_dao.dart';
import 'package:news_app_clean_architecture_bloc/features/daily_news/data/data_sources/local/tables/article_table.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [ArticlesTable],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  late final articleDao = ArticleDao(this);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_database.sqlite'));

    return NativeDatabase.createInBackground(file);
  });
}