import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:livro/core/debouncer.dart';

void main() {
  test('sair aguarda a gravação em curso e o último progresso', () async {
    final gate = Completer<void>();
    final saved = <int>[];
    final debouncer = Debouncer<int>(
      duration: const Duration(days: 1),
      onFlush: (value) async {
        if (value == 1) await gate.future;
        saved.add(value);
      },
    );
    debouncer.schedule(1);
    final first = debouncer.flush();
    debouncer.schedule(2);
    final exit = debouncer.flush();
    gate.complete();
    await Future.wait([first, exit]);
    expect(saved, [1, 2]);
    debouncer.dispose();
  });
}
