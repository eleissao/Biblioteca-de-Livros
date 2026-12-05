import 'dart:ui';

import 'package:web/web.dart' as web;

const _background = '--livro-page-background';

web.CSSStyleDeclaration? get _pageStyle =>
    (web.document.documentElement as web.HTMLElement?)?.style;

web.HTMLMetaElement? get _theme =>
    web.document.querySelector('meta[name="theme-color"]')
        as web.HTMLMetaElement?;

void Function() saveWebStatusColor() {
  final theme = _theme?.content;
  final style = _pageStyle;
  final background = style?.getPropertyValue(_background) ?? '';
  return () {
    if (theme != null) _theme?.content = theme;
    if (background.isEmpty) {
      style?.removeProperty(_background);
    } else {
      style?.setProperty(_background, background);
    }
  };
}

void setWebStatusColor(Color color) {
  final rgb = color.toARGB32() & 0xffffff;
  final cssColor = '#${rgb.toRadixString(16).padLeft(6, '0')}';
  _theme?.content = cssColor;
  _pageStyle?.setProperty(_background, cssColor);
}
