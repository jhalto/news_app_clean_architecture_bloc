import 'package:drift/drift.dart';

class ArticlesTable extends Table {
  TextColumn get id => text().nullable()();

  TextColumn get sourceId => text().nullable()();
  TextColumn get sourceName => text()();

  TextColumn get author => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get url => text()();
  TextColumn get urlToImage => text().nullable()();
  DateTimeColumn get publishedAt => dateTime().nullable()();
  TextColumn get content => text().nullable()();

  @override
  Set<Column> get primaryKey => {url};
}