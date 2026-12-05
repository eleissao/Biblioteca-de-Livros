import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdfrx/pdfrx.dart';

import 'failures.dart';

/// Resultado da inspeção de um PDF na importação.
class PdfProbe {
  const PdfProbe({required this.pageCount, this.coverJpeg});

  final int pageCount;
  final Uint8List? coverJpeg;
}

/// Página de texto estruturado para o modo adaptado.
class PdfTextPage {
  const PdfTextPage({
    required this.pageNumber,
    required this.paragraphs,
    required this.hasText,
  });

  final int pageNumber;
  final List<String> paragraphs;
  final bool hasText;

  static const empty = PdfTextPage(
    pageNumber: 0,
    paragraphs: <String>[],
    hasText: false,
  );
}

/// Abre o PDF uma única vez e extrai páginas sob demanda.
class PdfTextSession {
  PdfTextSession._(this._document);

  final PdfDocument _document;

  int get pageCount => _document.pages.length;

  Future<PdfTextPage> loadPage(int pageNumber) async {
    if (pageNumber < 1 || pageNumber > pageCount) {
      return PdfTextPage.empty;
    }
    final page = _document.pages[pageNumber - 1];
    final text = await page.loadStructuredText(ensureLoaded: true);
    return _buildPage(pageNumber, text);
  }

  Future<void> dispose() => _document.dispose();

  PdfTextPage _buildPage(int pageNumber, PdfPageText text) {
    final fullText = text.fullText.trim();
    if (fullText.isEmpty) {
      return PdfTextPage(
        pageNumber: pageNumber,
        paragraphs: const <String>[],
        hasText: false,
      );
    }

    final fragments = text.fragments
        .where((f) => f.text.trim().isNotEmpty)
        .toList();
    if (fragments.isEmpty) {
      return PdfTextPage(
        pageNumber: pageNumber,
        paragraphs: _paragraphsFromPlainText(fullText),
        hasText: true,
      );
    }

    fragments.sort((a, b) {
      final dy = a.bounds.top - b.bounds.top;
      if (dy.abs() > 1.5) {
        return dy.compareTo(0);
      }
      return a.bounds.left.compareTo(b.bounds.left);
    });

    final lines = <_Line>[];
    for (final fragment in fragments) {
      final height = math.max(
        fragment.bounds.bottom - fragment.bounds.top,
        1.0,
      );
      if (lines.isNotEmpty && lines.last.accepts(fragment, height)) {
        lines.last.add(fragment);
      } else {
        lines.add(_Line(fragment));
      }
    }

    final paragraphs = <String>[];
    final buffer = <String>[];
    double? previousBottom;
    double? previousHeight;
    for (final line in lines) {
      final value = line.text.trim();
      if (value.isEmpty) {
        continue;
      }
      final gap = previousBottom == null ? 0.0 : line.top - previousBottom;
      final newParagraph =
          previousBottom != null &&
          gap > math.max(previousHeight ?? line.height, 1.0) * 0.85;
      if (newParagraph && buffer.isNotEmpty) {
        paragraphs.add(_joinLines(buffer));
        buffer.clear();
      }
      buffer.add(value);
      previousBottom = line.bottom;
      previousHeight = line.height;
    }
    if (buffer.isNotEmpty) {
      paragraphs.add(_joinLines(buffer));
    }

    return PdfTextPage(
      pageNumber: pageNumber,
      paragraphs: paragraphs.where((p) => p.trim().isNotEmpty).toList(),
      hasText: true,
    );
  }

  static List<String> _paragraphsFromPlainText(String text) {
    final blocks = text
        .split(RegExp(r'\n\s*\n'))
        .map((b) => b.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((b) => b.isNotEmpty)
        .toList();
    if (blocks.isNotEmpty) {
      return blocks;
    }
    return <String>[text.replaceAll(RegExp(r'\s+'), ' ').trim()];
  }

  static String _joinLines(List<String> lines) {
    final buffer = StringBuffer();
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (i == 0) {
        buffer.write(line);
        continue;
      }
      final previous = buffer.toString();
      if (previous.endsWith('-') || previous.endsWith('—')) {
        // Hifenização quebrada entre linhas: junta a palavra.
        buffer
          ..clear()
          ..write(previous.substring(0, previous.length - 1))
          ..write(line);
      } else {
        buffer
          ..write(' ')
          ..write(line);
      }
    }
    return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class _Line {
  _Line(PdfPageTextFragment first)
    : top = first.bounds.top,
      bottom = first.bounds.bottom,
      _fragments = [first];

  final List<PdfPageTextFragment> _fragments;
  final double top;
  double bottom;

  double get height => math.max(bottom - top, 1.0);

  bool accepts(PdfPageTextFragment fragment, double height) {
    final overlap =
        math.min(bottom, fragment.bounds.bottom) -
        math.max(top, fragment.bounds.top);
    return overlap >
        math.min(height, fragment.bounds.bottom - fragment.bounds.top) * 0.4;
  }

  void add(PdfPageTextFragment fragment) {
    _fragments.add(fragment);
    if (fragment.bounds.bottom > bottom) {
      bottom = fragment.bounds.bottom;
    }
  }

  String get text {
    final ordered = [..._fragments]
      ..sort((a, b) => a.bounds.left.compareTo(b.bounds.left));
    return ordered
        .map((f) => f.text.trim())
        .where((t) => t.isNotEmpty)
        .join(' ');
  }
}

/// Operações sobre PDFs: inspeção, capa e extração de texto.
class PdfService {
  const PdfService();

  /// Abre o PDF, conta páginas e tenta gerar a capa da primeira página.
  ///
  /// Falha de capa não interrompe a importação: [PdfProbe.coverJpeg] fica nulo.
  Future<PdfProbe> probe(File file, {int coverWidth = 560}) async {
    PdfDocument? document;
    try {
      document = await PdfDocument.openFile(file.path);
      final pageCount = document.pages.length;
      Uint8List? cover;
      try {
        cover = await _renderCover(document, coverWidth);
      } catch (_) {
        cover = null;
      }
      return PdfProbe(pageCount: pageCount, coverJpeg: cover);
    } on PdfPasswordException {
      throw AppFailure.passwordProtected;
    } catch (error) {
      throw AppFailure(
        FailureKind.corruptedPdf,
        AppFailure.corruptedPdf.message,
        detail: error.toString(),
      );
    } finally {
      await document?.dispose();
    }
  }

  Future<Uint8List?> _renderCover(PdfDocument document, int targetWidth) async {
    if (document.pages.isEmpty) {
      return null;
    }
    final page = document.pages.first;
    await page.ensureLoaded();
    if (page.width <= 0 || page.height <= 0) {
      return null;
    }
    final width = targetWidth;
    final height = (width * page.height / page.width).round().clamp(1, 20000);
    final image = await page.render(
      width: width,
      height: height,
      fullWidth: width.toDouble(),
      fullHeight: height.toDouble(),
    );
    if (image == null) {
      return null;
    }
    try {
      final frame = img.Image.fromBytes(
        width: image.width,
        height: image.height,
        bytes: image.pixels.buffer,
        numChannels: 4,
        order: img.ChannelOrder.bgra,
      );
      return img.encodeJpg(frame, quality: 84);
    } finally {
      image.dispose();
    }
  }

  Future<PdfTextSession> openTextSession(File file) async {
    try {
      final document = await PdfDocument.openFile(file.path);
      return PdfTextSession._(document);
    } on PdfPasswordException {
      throw AppFailure.passwordProtected;
    } catch (error) {
      throw AppFailure(
        FailureKind.corruptedPdf,
        AppFailure.corruptedPdf.message,
        detail: error.toString(),
      );
    }
  }
}
