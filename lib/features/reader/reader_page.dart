import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:window_manager/window_manager.dart';

import '../../app/providers.dart';
import '../../app/theme/app_tokens.dart';
import '../../core/debouncer.dart';
import '../../core/pdf_service.dart';
import '../../data/app_database.dart';
import '../../data/library_repository.dart';
import 'reader_settings.dart';
import 'reader_settings_panel.dart';
import 'reader_status_bar.dart';

class ReaderPage extends ConsumerWidget {
  const ReaderPage({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(bookByIdProvider(bookId));

    return book.when(
      loading: () => const _ReaderMessage(
        icon: Icons.hourglass_empty_rounded,
        title: 'Abrindo o livro',
        message: 'Carregando o PDF e a última página lida.',
        loading: true,
      ),
      error: (error, stack) => _ReaderMessage(
        icon: Icons.error_outline_rounded,
        title: 'Não foi possível abrir o livro',
        message: 'Feche e tente novamente.',
      ),
      data: (row) {
        if (row == null) {
          return const _ReaderMessage(
            icon: Icons.search_off_rounded,
            title: 'Livro não encontrado',
            message: 'Ele pode ter sido removido da biblioteca.',
          );
        }
        final pdf = ref.watch(storedPdfProvider(row.storedPath));
        return pdf.when(
          loading: () => const _ReaderLoading(title: 'Abrindo o PDF'),
          error: (error, stack) => const _ReaderMessage(
            icon: Icons.error_outline_rounded,
            title: 'Não foi possível abrir o PDF',
            message: 'Feche e tente novamente.',
          ),
          data: (file) => file == null
              ? const _ReaderMessage(
                  icon: Icons.insert_drive_file_outlined,
                  title: 'Arquivo ausente',
                  message:
                      'O PDF deste livro não está mais no armazenamento do '
                      'aplicativo. Exclua o livro e importe novamente.',
                )
              : _ReaderView(
                  key: ValueKey(row.id),
                  book: row,
                  location: file.location,
                ),
        );
      },
    );
  }
}

class _ReaderView extends ConsumerStatefulWidget {
  const _ReaderView({super.key, required this.book, required this.location});

  final BookRow book;
  final String location;

  @override
  ConsumerState<_ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends ConsumerState<_ReaderView>
    with WidgetsBindingObserver {
  final PdfViewerController _pdf = PdfViewerController();
  final ScrollController _textScroll = ScrollController(
    keepScrollOffset: false,
  );

  late final LibraryRepository _library;
  late final Debouncer<int> _progress;
  late ReaderMode _mode;

  int _page = 1;
  int _restoredPage = 1;
  bool _restored = false;
  double _textOffset = 0;
  bool _controlsVisible = true;
  bool _fullscreen = false;
  Timer? _hideTimer;

  Future<PdfTextSession>? _textSession;
  PdfTextPage? _textPage;
  bool _loadingText = false;
  bool _textFailed = false;
  int _textRequest = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _library = ref.read(libraryRepositoryProvider);
    _mode = ref.read(readerSettingsControllerProvider).mode;
    _progress = Debouncer<int>(
      duration: Duration(milliseconds: kIsWeb ? 200 : 1500),
      onFlush: _persistPage,
    );
    _textScroll.addListener(() {
      if (_mode == ReaderMode.adapted && !_loadingText) {
        _textOffset = _textScroll.offset;
        _progress.schedule(_page);
      }
    });
    _restore();
    _hideTimer = Timer(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hideTimer?.cancel();
    _progress.flush();
    _progress.dispose();
    final textSession = _textSession;
    if (textSession != null) {
      unawaited(
        textSession.then<void>(
          (session) => session.dispose(),
          onError: (Object _, StackTrace _) {},
        ),
      );
    }
    _textScroll.dispose();
    if (_fullscreen) {
      if (defaultTargetPlatform == TargetPlatform.linux) {
        unawaited(windowManager.setFullScreen(false));
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      }
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _progress.flush();
    }
  }

  Future<void> _restore() async {
    final progress = await _library.getProgress(widget.book.id);
    final page = (progress?.page ?? 1).clamp(1, widget.book.pageCount);
    await _library.touchBook(widget.book.id, DateTime.now());
    if (!mounted) {
      return;
    }
    setState(() {
      _textOffset = progress?.pageOffset ?? 0;
      _restoredPage = page;
      _page = page;
      _restored = true;
    });
    if (_mode == ReaderMode.adapted) {
      _loadText(page);
    }
  }

  Future<void> _persistPage(int page) {
    return _library.saveProgress(
      bookId: widget.book.id,
      page: page,
      totalPages: widget.book.pageCount,
      pageOffset: _mode == ReaderMode.adapted ? _textOffset : 0,
    );
  }

  void _setMode(ReaderMode mode) {
    if (_mode == mode) {
      return;
    }
    setState(() => _mode = mode);
    ref.read(readerSettingsControllerProvider.notifier).setMode(mode);
    if (mode == ReaderMode.adapted) {
      _loadText(_page);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pdf.isReady) {
          _pdf.goToPage(pageNumber: _page);
        }
      });
    }
  }

  Future<void> _loadText(int page) async {
    if (_mode != ReaderMode.adapted) {
      return;
    }
    if (_textPage?.pageNumber == page && !_textFailed && !_loadingText) {
      return;
    }
    final request = ++_textRequest;
    setState(() {
      _loadingText = true;
      _textFailed = false;
    });

    try {
      final opening = _textSession ??= ref
          .read(pdfServiceProvider)
          .openTextSession(widget.location);
      final session = await opening.onError<Object>((error, stack) {
        if (identical(_textSession, opening)) _textSession = null;
        Error.throwWithStackTrace(error, stack);
      });
      if (!mounted || request != _textRequest || _page != page) return;
      final result = await session.loadPage(page);
      if (!mounted || request != _textRequest || _page != page) {
        return;
      }
      setState(() {
        _textPage = result;
        _loadingText = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            request == _textRequest &&
            _mode == ReaderMode.adapted &&
            _textScroll.hasClients) {
          _textScroll.jumpTo(
            _textOffset.clamp(0, _textScroll.position.maxScrollExtent),
          );
        }
      });
    } catch (_) {
      if (!mounted || request != _textRequest) {
        return;
      }
      setState(() {
        _loadingText = false;
        _textFailed = true;
      });
    }
  }

  void _onPageChanged(int? page) {
    if (_mode != ReaderMode.original || page == null || page == _page) {
      return;
    }
    setState(() => _page = page);
    _progress.schedule(page);
    if (kIsWeb) unawaited(_progress.flush());
  }

  void _goToPage(int page) {
    final target = page.clamp(1, widget.book.pageCount);
    if (target == _page ||
        !_restored ||
        (_mode == ReaderMode.original && !_pdf.isReady)) {
      return;
    }
    _textOffset = 0;
    setState(() => _page = target);
    _progress.schedule(target);
    if (kIsWeb) unawaited(_progress.flush());
    if (_mode == ReaderMode.adapted) {
      _loadText(target);
    } else {
      _pdf.goToPage(pageNumber: target);
    }
  }

  void _toggleControls() {
    _hideTimer?.cancel();
    setState(() => _controlsVisible = !_controlsVisible);
  }

  Future<void> _toggleFullscreen() async {
    if (kIsWeb) return;
    final next = !_fullscreen;
    setState(() => _fullscreen = next);
    if (defaultTargetPlatform == TargetPlatform.linux) {
      await windowManager.setFullScreen(next);
      return;
    }
    await SystemChrome.setEnabledSystemUIMode(
      next ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  Future<void> _exit() async {
    await _progress.flush();
    if (!mounted) {
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/library');
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.space) {
      _goToPage(_page + 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.pageUp) {
      _goToPage(_page - 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyF) {
      _toggleFullscreen();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      if (_fullscreen) {
        _toggleFullscreen();
        return KeyEventResult.handled;
      }
      _exit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final settings = ref.watch(readerSettingsControllerProvider);
    ref.listen(readerSettingsControllerProvider.select((s) => s.mode), (
      previous,
      next,
    ) {
      if (next != _mode) {
        setState(() => _mode = next);
        if (next == ReaderMode.adapted) {
          _loadText(_page);
        }
      }
    });

    final textStyle = Theme.of(context).textTheme;
    final adapted = _mode == ReaderMode.adapted;
    final background = adapted
        ? Color(settings.backgroundColor)
        : tokens.background;
    final topBackground = adapted ? background : tokens.surface;

    return ReaderStatusBar(
      color: _controlsVisible ? topBackground : background,
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: Scaffold(
          backgroundColor: background,
          body: Stack(
            children: [
              Positioned.fill(
                child: SafeArea(
                  child: _restored
                      ? _ReadingGestures(
                          mode: _mode,
                          canSwipe: () =>
                              adapted ||
                              (_pdf.isReady &&
                                  _pdf.currentZoom <= _pdf.coverScale * 1.02),
                          onSwipe: (step) => _goToPage(_page + step),
                          onTap: adapted ? _toggleControls : null,
                          child: IndexedStack(
                            index: adapted ? 1 : 0,
                            children: [
                              _buildOriginal(tokens),
                              _buildAdapted(settings, textStyle),
                            ],
                          ),
                        )
                      : _ReaderLoading(title: widget.book.title),
                ),
              ),
              _TopBar(
                visible: _controlsVisible,
                title: widget.book.title,
                subtitle: 'Página $_page de ${widget.book.pageCount}',
                mode: _mode,
                fullscreen: _fullscreen,
                background: topBackground,
                foreground: adapted
                    ? Color(settings.textColor)
                    : tokens.textPrimary,
                onBack: _exit,
                onToggleMode: () => _setMode(
                  _mode == ReaderMode.original
                      ? ReaderMode.adapted
                      : ReaderMode.original,
                ),
                onSettings: () => showReaderSettingsSheet(context),
                onFullscreen: _toggleFullscreen,
              ),
              _BottomBar(
                visible: _controlsVisible,
                page: _page,
                totalPages: widget.book.pageCount,
                onPrevious: () => _goToPage(_page - 1),
                onNext: () => _goToPage(_page + 1),
                onGoToPage: _goToPage,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOriginal(AppTokens tokens) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _toggleControls,
      child: PdfViewer.file(
        widget.location,
        controller: _pdf,
        initialPageNumber: _restoredPage,
        params: PdfViewerParams(
          backgroundColor: tokens.background,
          isVisible: _mode == ReaderMode.original,
          layoutStrategy: const SequentialPagesLayout(
            fitMode: PdfFitMode.fit,
            margin: 12,
            spacing: 12,
          ),
          onPageChanged: _onPageChanged,
          onGeneralTap: (_, _, details) {
            if (details.type == PdfViewerGeneralTapType.tap) {
              _toggleControls();
            }
            return false;
          },
        ),
      ),
    );
  }

  Widget _buildAdapted(ReaderSettings settings, TextTheme textStyle) {
    final page = _textPage?.pageNumber == _page ? _textPage : null;
    final textColor = Color(settings.textColor);
    final background = Color(settings.backgroundColor);
    final showCover = _mode == ReaderMode.adapted && _page == 1;
    final paragraphs = page?.paragraphs ?? const <String>[];

    Widget content;
    if (_textFailed && !showCover) {
      content = _AdaptedNotice(
        color: textColor,
        icon: Icons.error_outline_rounded,
        title: 'Não foi possível extrair o texto',
        message:
            'O PDF pode estar protegido, corrompido ou usar uma '
            'codificação não suportada. O modo original continua disponível.',
        action: OutlinedButton(
          onPressed: () => _setMode(ReaderMode.original),
          style: OutlinedButton.styleFrom(
            foregroundColor: textColor,
            side: BorderSide(color: textColor.withValues(alpha: 0.4)),
          ),
          child: const Text('Usar modo original'),
        ),
      );
    } else if (page == null && !showCover) {
      content = Center(
        child: CircularProgressIndicator(
          color: textColor.withValues(alpha: 0.7),
        ),
      );
    } else if (!showCover && page?.hasText == false) {
      content = _AdaptedNotice(
        color: textColor,
        icon: Icons.image_not_supported_outlined,
        title: 'Esta página não tem texto extraível',
        message:
            'Digitalizações e páginas só com imagens precisam do modo '
            'original. Reconhecimento de texto (OCR) não faz parte desta '
            'versão.',
        action: OutlinedButton(
          onPressed: () => _setMode(ReaderMode.original),
          style: OutlinedButton.styleFrom(
            foregroundColor: textColor,
            side: BorderSide(color: textColor.withValues(alpha: 0.4)),
          ),
          child: const Text('Usar modo original'),
        ),
      );
    } else {
      content = SelectionArea(
        child: ListView(
          controller: _textScroll,
          padding: EdgeInsets.fromLTRB(
            settings.margins,
            104,
            settings.margins,
            124,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showCover) ...[
                      _AdaptedCover(
                        title: widget.book.title,
                        path: widget.book.coverPath,
                        color: textColor,
                      ),
                      if (page?.hasText == true) const SizedBox(height: 32),
                    ],
                    for (var i = 0; i < paragraphs.length; i++) ...[
                      if (i > 0) SizedBox(height: settings.fontSize * 0.85),
                      Text(
                        paragraphs[i],
                        textAlign: TextAlign.justify,
                        style: TextStyle(
                          fontFamily: settings.fontFamily,
                          fontSize: settings.fontSize,
                          height: settings.lineHeight,
                          color: textColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: background,
      child: Stack(
        children: [
          Positioned.fill(child: content),
          if (_loadingText)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: LinearProgressIndicator(
                minHeight: 2,
                color: textColor.withValues(alpha: 0.6),
                backgroundColor: Colors.transparent,
              ),
            ),
          if (page != null && page.hasText && !_loadingText)
            Positioned(
              right: 16,
              bottom: 14,
              child: IgnorePointer(
                child: Text(
                  '${page.pageNumber}',
                  style: textStyle.labelSmall?.copyWith(
                    color: textColor.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AdaptedCover extends ConsumerWidget {
  const _AdaptedCover({
    required this.title,
    required this.path,
    required this.color,
  });

  final String title;
  final String? path;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titlePage = Text(
      title,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: color),
    );
    final coverPath = path;
    final bytes = coverPath == null || coverPath.isEmpty
        ? null
        : ref.watch(coverBytesProvider(coverPath)).value;
    if (bytes == null) return titlePage;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * 0.65,
        ),
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          semanticLabel: 'Capa de $title',
          errorBuilder: (context, error, stack) => titlePage,
        ),
      ),
    );
  }
}

class _ReadingGestures extends StatefulWidget {
  const _ReadingGestures({
    required this.mode,
    required this.canSwipe,
    required this.onSwipe,
    required this.onTap,
    required this.child,
  });

  final ReaderMode mode;
  final bool Function() canSwipe;
  final ValueChanged<int> onSwipe;
  final VoidCallback? onTap;
  final Widget child;

  @override
  State<_ReadingGestures> createState() => _ReadingGesturesState();
}

class _ReadingGesturesState extends State<_ReadingGestures> {
  final _pointers = <int>{};
  PointerDownEvent? _start;
  bool _moved = false;
  bool _swipe = false;

  @override
  void didUpdateWidget(_ReadingGestures oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode) _start = null;
  }

  @override
  Widget build(BuildContext context) {
    // Observe pointer motion without competing with PDF zoom or text selection.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _pointers.add(event.pointer);
        _start = _pointers.length == 1 && event.buttons == kPrimaryButton
            ? event
            : null;
        _moved = false;
        _swipe =
            _start != null &&
            event.kind == PointerDeviceKind.touch &&
            widget.canSwipe();
      },
      onPointerMove: (event) {
        final start = _start;
        if (start == null || event.pointer != start.pointer) return;
        final delta = event.position - start.position;
        final slop = computeHitSlop(
          event.kind,
          MediaQuery.gestureSettingsOf(context),
        );
        if (!_moved && delta.distance > slop) {
          _moved = true;
          _swipe =
              _swipe &&
              delta.dx.abs() > delta.dy.abs() &&
              event.timeStamp - start.timeStamp < kLongPressTimeout;
        }
      },
      onPointerCancel: (event) {
        _pointers.remove(event.pointer);
        _start = null;
      },
      onPointerUp: (event) {
        final start = _start;
        _pointers.remove(event.pointer);
        _start = null;
        if (start == null || event.pointer != start.pointer) return;

        final elapsed = event.timeStamp - start.timeStamp;
        final delta = event.position - start.position;
        if (_swipe &&
            widget.canSwipe() &&
            elapsed < const Duration(milliseconds: 650) &&
            delta.dx.abs() >= 64 &&
            delta.dx.abs() >= delta.dy.abs() * 1.5) {
          widget.onSwipe(delta.dx < 0 ? 1 : -1);
        } else if (!_moved && elapsed < kLongPressTimeout) {
          widget.onTap?.call();
        }
      },
      child: widget.child,
    );
  }
}

class _ReaderLoading extends StatelessWidget {
  const _ReaderLoading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: tokens.primary),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.visible,
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.fullscreen,
    required this.background,
    required this.foreground,
    required this.onBack,
    required this.onToggleMode,
    required this.onSettings,
    required this.onFullscreen,
  });

  final bool visible;
  final String title;
  final String subtitle;
  final ReaderMode mode;
  final bool fullscreen;
  final Color background;
  final Color foreground;
  final VoidCallback onBack;
  final VoidCallback onToggleMode;
  final VoidCallback onSettings;
  final VoidCallback onFullscreen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final adapted = mode == ReaderMode.adapted;

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      left: 0,
      right: 0,
      top: visible ? 0.0 : -140.0,
      child: IgnorePointer(
        ignoring: !visible,
        child: Container(
          decoration: BoxDecoration(
            color: background,
            border: Border(bottom: BorderSide(color: tokens.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    color: foreground,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Voltar',
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(color: foreground),
                        ),
                        Text(
                          '$subtitle · ${adapted ? 'adaptado' : 'original'}',
                          style: text.bodySmall?.copyWith(
                            color: foreground.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    color: foreground,
                    onPressed: onToggleMode,
                    icon: Icon(
                      adapted
                          ? Icons.picture_as_pdf_outlined
                          : Icons.format_align_left_rounded,
                    ),
                    tooltip: adapted
                        ? 'Ver layout original'
                        : 'Ler no modo adaptado',
                  ),
                  if (adapted)
                    IconButton(
                      color: foreground,
                      onPressed: onSettings,
                      icon: const Icon(Icons.text_fields_rounded),
                      tooltip: 'Ajustes de leitura',
                    ),
                  if (!kIsWeb)
                    IconButton(
                      color: foreground,
                      onPressed: onFullscreen,
                      icon: Icon(
                        fullscreen
                            ? Icons.fullscreen_exit_rounded
                            : Icons.fullscreen_rounded,
                      ),
                      tooltip: fullscreen ? 'Sair da tela cheia' : 'Tela cheia',
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatefulWidget {
  const _BottomBar({
    required this.visible,
    required this.page,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
    required this.onGoToPage,
  });

  final bool visible;
  final int page;
  final int totalPages;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onGoToPage;

  @override
  State<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<_BottomBar> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final safeTotal = widget.totalPages <= 0 ? 1 : widget.totalPages;
    final currentPage = widget.page.clamp(1, safeTotal);
    final value = (_dragValue ?? currentPage.toDouble())
        .clamp(1.0, safeTotal.toDouble())
        .toDouble();
    final shown = value.round();
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      left: 0,
      right: 0,
      bottom: widget.visible ? 0.0 : -160.0,
      child: IgnorePointer(
        ignoring: !widget.visible,
        child: Container(
          decoration: BoxDecoration(
            color: tokens.surface.withValues(alpha: 0.97),
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: currentPage > 1 ? widget.onPrevious : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'Página anterior',
                  ),
                  Text(
                    '$shown / $safeTotal',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: tokens.textPrimary),
                  ),
                  Expanded(
                    child: Slider(
                      value: value,
                      min: 1,
                      max: safeTotal.toDouble(),
                      divisions: safeTotal > 1 ? safeTotal - 1 : null,
                      onChanged: (next) => setState(() => _dragValue = next),
                      onChangeEnd: (next) {
                        setState(() => _dragValue = null);
                        widget.onGoToPage(next.round());
                      },
                      label: shown.toString(),
                    ),
                  ),
                  IconButton(
                    onPressed: currentPage < safeTotal ? widget.onNext : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'Próxima página',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdaptedNotice extends StatelessWidget {
  const _AdaptedNotice({
    required this.color,
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String message;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 42, color: color.withValues(alpha: 0.6)),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(color: color),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: color.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 20),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/library');
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Voltar',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading)
                  CircularProgressIndicator(color: tokens.primary)
                else
                  Icon(icon, size: 44, color: tokens.textSecondary),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: tokens.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
