/// Falhas de domínio com mensagens prontas para o usuário.
///
/// A interface nunca mostra caminhos internos nem stack traces. Cada falha
/// carrega um [kind] que permite à apresentação reagir de forma específica
/// (por exemplo, oferecer abrir um livro duplicado) sem comparar strings.
enum FailureKind {
  fileNotFound,
  invalidPdf,
  corruptedPdf,
  passwordProtected,
  duplicate,
  noSpace,
  copy,
  cover,
  coversNotSupported,
  database,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure(this.kind, this.message, {this.detail, this.bookId});

  final FailureKind kind;
  final String message;
  final String? detail;

  /// Preenchido quando [kind] é [FailureKind.duplicate] e o livro já existe.
  final String? bookId;

  @override
  String toString() => message;

  static const fileNotFound = AppFailure(
    FailureKind.fileNotFound,
    'O arquivo selecionado não foi encontrado. Ele pode ter sido movido ou excluído.',
  );

  static const invalidPdf = AppFailure(
    FailureKind.invalidPdf,
    'Este arquivo não é um PDF válido.',
  );

  static const corruptedPdf = AppFailure(
    FailureKind.corruptedPdf,
    'O PDF está corrompido ou incompleto e não pôde ser aberto.',
  );

  static const passwordProtected = AppFailure(
    FailureKind.passwordProtected,
    'Este PDF está protegido por senha. Nesta versão não é possível abri-lo.',
  );

  static const noSpace = AppFailure(
    FailureKind.noSpace,
    'Não há espaço suficiente no armazenamento para importar este PDF.',
  );

  static const copyFailed = AppFailure(
    FailureKind.copy,
    'Não foi possível copiar o PDF para o armazenamento do aplicativo.',
  );

  static const databaseFailed = AppFailure(
    FailureKind.database,
    'Não foi possível salvar o livro no banco de dados.',
  );
}
