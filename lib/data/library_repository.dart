import 'package:drift/drift.dart';

import 'app_database.dart';

/// Acesso à tabela de livros e ao progresso de leitura.
///
/// A camada de apresentação só vê [BookRow], [ProgressRow] e streams do Drift.
class LibraryRepository {
  LibraryRepository(this._db);

  final AppDatabase _db;

  Stream<List<BookRow>> watchBooks() {
    return (_db.select(_db.books)..orderBy([
          (b) =>
              OrderingTerm(expression: b.importedAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<BookRow>> watchRecentBooks({int limit = 8}) {
    return (_db.select(_db.books)
          ..orderBy([
            (b) => OrderingTerm(
              expression: coalesce([b.lastOpenedAt, b.importedAt]),
              mode: OrderingMode.desc,
            ),
          ])
          ..limit(limit))
        .watch();
  }

  Future<List<BookRow>> allBooks() {
    return _db.select(_db.books).get();
  }

  Future<BookRow?> findById(String id) {
    return (_db.select(
      _db.books,
    )..where((b) => b.id.equals(id))).getSingleOrNull();
  }

  Future<BookRow?> findByHash(String hash) {
    return (_db.select(
      _db.books,
    )..where((b) => b.fileHash.equals(hash))).getSingleOrNull();
  }

  Future<void> insertBook(BooksCompanion book) {
    return _db.into(_db.books).insert(book);
  }

  Future<void> touchBook(String id, DateTime when) {
    return (_db.update(_db.books)..where((b) => b.id.equals(id))).write(
      BooksCompanion(lastOpenedAt: Value(when)),
    );
  }

  Future<void> deleteBook(String id) {
    return (_db.delete(_db.books)..where((b) => b.id.equals(id))).go();
  }

  Stream<ProgressRow?> watchProgress(String bookId) {
    return (_db.select(
      _db.readingProgress,
    )..where((p) => p.bookId.equals(bookId))).watchSingleOrNull();
  }

  Future<ProgressRow?> getProgress(String bookId) {
    return (_db.select(
      _db.readingProgress,
    )..where((p) => p.bookId.equals(bookId))).getSingleOrNull();
  }

  Future<void> saveProgress({
    required String bookId,
    required int page,
    required int totalPages,
    double pageOffset = 0,
  }) {
    final safeTotal = totalPages <= 0 ? 1 : totalPages;
    final safePage = page.clamp(1, safeTotal);
    final percent = safeTotal <= 1 ? 1.0 : (safePage - 1) / (safeTotal - 1);
    return _db
        .into(_db.readingProgress)
        .insertOnConflictUpdate(
          ReadingProgressCompanion.insert(
            bookId: bookId,
            page: Value(safePage),
            totalPages: safeTotal,
            pageOffset: Value(pageOffset),
            percent: Value(percent.clamp(0.0, 1.0)),
            updatedAt: DateTime.now(),
          ),
        );
  }

  /// Stream que junta cada livro ao seu progresso, para a página inicial e a
  /// prateleira mostrarem "página X de Y" sem consultas N+1.
  Stream<List<BookWithProgress>> watchBooksWithProgress() {
    final query =
        _db.select(_db.books).join([
          leftOuterJoin(
            _db.readingProgress,
            _db.readingProgress.bookId.equalsExp(_db.books.id),
          ),
        ])..orderBy([
          OrderingTerm(
            expression: coalesce([
              _db.books.lastOpenedAt,
              _db.books.importedAt,
            ]),
            mode: OrderingMode.desc,
          ),
        ]);
    return query.watch().map(
      (rows) => rows
          .map(
            (row) => BookWithProgress(
              book: row.readTable(_db.books),
              progress: row.readTableOrNull(_db.readingProgress),
            ),
          )
          .toList(),
    );
  }
}

class BookWithProgress {
  const BookWithProgress({required this.book, this.progress});

  final BookRow book;
  final ProgressRow? progress;

  bool get started => progress != null && progress!.page > 1;
  bool get finished =>
      progress != null && progress!.page >= progress!.totalPages;
}
