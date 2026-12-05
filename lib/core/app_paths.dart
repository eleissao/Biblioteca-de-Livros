import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Diretórios privados do aplicativo.
///
/// Nada aqui aponta para a pasta escolhida pelo usuário: os PDFs são copiados
/// para cá, então mover ou excluir o arquivo original não afeta a biblioteca.
class AppPaths {
  const AppPaths({
    required this.support,
    required this.books,
    required this.covers,
    required this.temp,
  });

  final Directory support;
  final Directory books;
  final Directory covers;
  final Directory temp;

  String get databasePath => p.join(support.path, 'library.sqlite');

  /// Resolve os diretórios no armazenamento privado e garante que existam.
  static Future<AppPaths> resolve() async {
    final support = await getApplicationSupportDirectory();
    final temp = await getTemporaryDirectory();
    final books = Directory(p.join(support.path, 'books'));
    final covers = Directory(p.join(support.path, 'covers'));
    await books.create(recursive: true);
    await covers.create(recursive: true);
    return AppPaths(support: support, books: books, covers: covers, temp: temp);
  }

  /// Diretório de destino para um PDF importado.
  File bookFile(String id) => File(p.join(books.path, '$id.pdf'));

  /// Arquivo de capa para um livro.
  File coverFile(String id) => File(p.join(covers.path, '$id.jpg'));

  /// Confirma que [path] está dentro de um diretório que o app controla.
  bool ownsPath(String path) {
    final normalized = p.normalize(p.absolute(path));
    final roots = [books.path, covers.path, support.path];
    return roots.any((root) {
      final normalizedRoot = p.normalize(p.absolute(root));
      return p.equals(normalized, normalizedRoot) ||
          p.isWithin(normalizedRoot, normalized);
    });
  }
}
