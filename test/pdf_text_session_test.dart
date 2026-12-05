import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:livro/core/pdf_service.dart';
import 'package:pdfrx/pdfrx.dart';

import 'fixtures/reader_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reorganiza linhas do PDF sem separar palavras ou inverter parágrafos',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'livro_pdf_text_',
      );
      addTearDown(() => directory.delete(recursive: true));
      Pdfrx.cacheDirectoryPath = directory.path;
      await pdfrxFlutterInitialize();
      final file = File('${directory.path}/refluxo.pdf');
      await file.writeAsBytes(pdfWithTextAndBlankPage());

      final session = await const PdfService().openTextSession(file.path);
      addTearDown(session.dispose);

      final page = await session.loadPage(1);
      expect(page.hasText, isTrue);
      expect(page.paragraphs, [
        'Trecho de leitura',
        'Um parágrafo pode ocupar mais de uma linha — '
            'no PDF e ainda ser lido como um bloco.',
        'O segundo parágrafo conserva sua posição.',
      ]);

      final blankPage = await session.loadPage(2);
      expect(blankPage.hasText, isFalse);
      expect(blankPage.paragraphs, isEmpty);
    },
  );
}
