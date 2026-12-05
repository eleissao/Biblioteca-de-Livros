import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'reader_status_bar_stub.dart'
    if (dart.library.js_interop) 'reader_status_bar_web.dart';

class ReaderStatusBar extends StatefulWidget {
  const ReaderStatusBar({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  State<ReaderStatusBar> createState() => _ReaderStatusBarState();
}

class _ReaderStatusBarState extends State<ReaderStatusBar> {
  late final void Function() _restore;

  @override
  void initState() {
    super.initState();
    _restore = saveWebStatusColor();
    setWebStatusColor(widget.color);
  }

  @override
  void didUpdateWidget(ReaderStatusBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color) setWebStatusColor(widget.color);
  }

  @override
  void dispose() {
    _restore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = ThemeData.estimateBrightnessForColor(widget.color);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: widget.color,
        statusBarBrightness: brightness,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.viewPaddingOf(context).top,
            child: IgnorePointer(child: ColoredBox(color: widget.color)),
          ),
        ],
      ),
    );
  }
}
