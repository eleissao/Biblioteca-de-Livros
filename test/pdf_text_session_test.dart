import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:livro/core/pdf_service.dart';
import 'package:pdfrx/pdfrx.dart';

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
      await file.writeAsBytes(_pdfWithTextAndBlankPage());

      final session = await const PdfService().openTextSession(file);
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

List<int> _pdfWithTextAndBlankPage() {
  // A ordem dos comandos do PDF difere da ordem visual da página.
  const content = r'''
BT /F1 12 Tf 60 625 Td (O segundo par\341grafo conserva sua posi\347\343o.) Tj ET
BT /F1 12 Tf 60 674 Td (no PDF e ainda ser lido como um bloco.) Tj ET
BT /F1 20 Tf 60 730 Td (Trecho de leitura) Tj ET
BT /F1 12 Tf 60 690 Td (Um par\341grafo pode ocupar mais de uma linha \227) Tj ET
''';
  final objects = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R 4 0 R] /Count 2 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents 5 0 R '
        '/Resources << /Font << /F1 6 0 R >> >> >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] >>',
    '<< /Length ${content.length} >>\nstream\n${content}endstream',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
        '/Encoding /WinAnsiEncoding >>',
  ];
  final pdf = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(pdf.length);
    pdf.writeln('${i + 1} 0 obj\n${objects[i]}\nendobj');
  }
  final xref = pdf.length;
  pdf.writeln('xref\n0 ${objects.length + 1}\n0000000000 65535 f ');
  for (final offset in offsets) {
    pdf.writeln("${offset.toString().padLeft(10, '0')} 00000 n ");
  }
  pdf.write(
    'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
    'startxref\n$xref\n%%EOF\n',
  );
  return ascii.encode(pdf.toString());
}
