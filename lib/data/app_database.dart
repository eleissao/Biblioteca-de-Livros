import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Livros importados. O PDF vive no armazenamento privado do app, por isso o
/// caminho original nunca é usado depois da importação.
@DataClassName('BookRow')
@TableIndex(name: 'books_title', columns: {#title})
@TableIndex(name: 'books_last_opened', columns: {#lastOpenedAt})
class Books extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get originalFileName => text()();
  TextColumn get storedPath => text().unique()();
  TextColumn get coverPath => text().nullable()();
  IntColumn get pageCount => integer()();
  IntColumn get fileSize => integer()();
  TextColumn get fileHash => text().unique()();
  DateTimeColumn get importedAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Progresso por livro. A chave primária é o próprio livro, então cada livro
/// tem no máximo uma linha. A exclusão do livro apaga o progresso em cascata.
@DataClassName('ProgressRow')
class ReadingProgress extends Table {
  TextColumn get bookId =>
      text().references(Books, #id, onDelete: KeyAction.cascade)();
  IntColumn get page => integer().withDefault(const Constant(1))();
  IntColumn get totalPages => integer()();
  RealColumn get pageOffset => real().withDefault(const Constant(0))();
  RealColumn get percent => real().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {bookId};
}

/// Preferências em chave/valor com JSON tipado. É a fonte canônica de tema e
/// ajustes de leitura, com streams e migrações.
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [Books, ReadingProgress, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
