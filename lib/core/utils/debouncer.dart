import 'dart:async';
import 'package:flutter/foundation.dart';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({this.delay = const Duration(milliseconds: 300)});

  void call(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void cancel() {
    _timer?.cancel();
  }

  void flush() {
    _timer?.cancel();
    _timer = null;
  }

  Future<T> run<T>(Future<T> Function() callback) async {
    _timer?.cancel();
    final completer = Completer<T>();
    _timer = Timer(delay, () async {
      try {
        final result = await callback();
        if (!completer.isCompleted) {
          completer.complete(result);
        }
      } catch (e) {
        if (!completer.isCompleted) {
          completer.completeError(e);
        }
      }
    });
    return completer.future;
  }
}
