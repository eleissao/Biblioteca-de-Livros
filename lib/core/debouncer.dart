import 'dart:async';

/// Serializa gravações e permite aguardar todos os valores pendentes ao sair.
class Debouncer<T> {
  Debouncer({required this.duration, required this.onFlush});
  final Duration duration;
  final Future<void> Function(T value) onFlush;
  Timer? _timer;
  T? _pending;
  bool _hasPending = false;
  Future<void>? _running;
  bool get hasPending => _hasPending;

  void schedule(T value) {
    _pending = value;
    _hasPending = true;
    _timer?.cancel();
    _timer = Timer(duration, () => unawaited(flush()));
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    if (_running != null) {
      await _running;
      return flush();
    }
    if (!_hasPending) return;
    final value = _pending as T;
    _hasPending = false;
    final operation = onFlush(value);
    _running = operation;
    try {
      await operation;
    } finally {
      _running = null;
    }
    if (_hasPending) await flush();
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _pending = null;
    _hasPending = false;
  }

  void dispose() => cancel();
}
