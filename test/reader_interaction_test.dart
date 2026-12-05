import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livro/app/app.dart';
import 'package:livro/app/providers.dart';
import 'package:livro/data/app_database.dart';
import 'package:livro/features/reader/reader_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

import 'fixtures/reader_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late File pdf;
  setUpAll(() async {
    final directory = await Directory.systemTemp.createTemp('livro_reader_');
    addTearDown(() => directory.delete(recursive: true));
    Pdfrx.cacheDirectoryPath = directory.path;
    await pdfrxFlutterInitialize();
    pdf = await File('${directory.path}/leitura.pdf')
        .writeAsBytes(pdfWithTextAndBlankPage());
  });

  testWidgets('toques no PDF original alternam as duas barras', (tester) async {
    await _openReader(tester, pdf, ReaderMode.original);
    final viewer = find.byType(PdfViewer);
    await _waitFor(
      tester,
      () => tester.widget<PdfViewer>(viewer).controller?.isReady ?? false,
    );

    final pageCenter = tester.getCenter(viewer);
    _expectControls(visible: true, mode: ReaderMode.original);
    await tester.tapAt(pageCenter);
    await _finishTap(tester);
    _expectControls(visible: false, mode: ReaderMode.original);
    await tester.tapAt(pageCenter);
    await _finishTap(tester);
    _expectControls(visible: true, mode: ReaderMode.original);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'texto justificado permite tocar e arrastar sem perder os controles',
    (tester) async {
      await _openReader(tester, pdf, ReaderMode.adapted);
      final paragraph = find.textContaining('Um parágrafo pode ocupar');
      await _waitFor(tester, () => paragraph.evaluate().isNotEmpty);
      expect(tester.widget<Text>(paragraph).textAlign, TextAlign.justify);

      expect(tester.getSize(paragraph).width, 720);
      _expectControls(visible: true, mode: ReaderMode.adapted);
      await tester.tap(paragraph);
      await _finishTap(tester);
      _expectControls(visible: false, mode: ReaderMode.adapted);
      await tester.drag(paragraph, const Offset(0, -100));
      await _finishTap(tester);
      _expectControls(visible: false, mode: ReaderMode.adapted);
      await tester.tap(paragraph, kind: PointerDeviceKind.mouse);
      await _finishTap(tester);
      _expectControls(visible: true, mode: ReaderMode.adapted);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

Future<void> _openReader(WidgetTester tester, File pdf, ReaderMode mode) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);

  await tester.runAsync(() async {
    await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            id: 'book',
            title: 'Leitura de teste',
            originalFileName: 'leitura.pdf',
            storedPath: pdf.path,
            pageCount: 2,
            fileSize: pdf.lengthSync(),
            fileHash: 'book',
            importedAt: DateTime(2026),
          ),
        );
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialLocationProvider.overrideWithValue('/reader/book'),
        initialReaderSettingsProvider.overrideWithValue(
          ReaderSettings(mode: mode),
        ),
      ],
      child: const LivroApp(),
    ),
  );
  await _waitFor(
    tester,
    () => find.byType(PdfViewer, skipOffstage: false).evaluate().isNotEmpty,
  );
}

Future<void> _waitFor(WidgetTester tester, bool Function() ready) async {
  for (var i = 0; i < 100 && !ready(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(ready(), isTrue);
}

Future<void> _finishTap(WidgetTester tester) async {
  await tester.pump(kDoubleTapTimeout);
  await tester.pump(const Duration(milliseconds: 250));
}

void _expectControls({required bool visible, required ReaderMode mode}) {
  final expected = visible ? findsOneWidget : findsNothing;
  for (final tooltip in [
    'Voltar',
    'Próxima página',
    mode == ReaderMode.original
        ? 'Ler no modo adaptado'
        : 'Ver layout original',
  ]) {
    expect(find.byTooltip(tooltip).hitTestable(), expected);
  }
}
