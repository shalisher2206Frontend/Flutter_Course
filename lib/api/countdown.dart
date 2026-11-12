import 'package:flutter/foundation.dart';

Stream<int> countdown(int from) async* {
  for (int i = from; i >= 0; i--) {
    await Future<void>.delayed(const Duration(seconds: 1));

    yield i;
    debugPrint('tick $i');
  }
}