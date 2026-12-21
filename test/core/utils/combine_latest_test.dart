import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/core/utils/combine_latest.dart';

void main() {
  test('emits only after both emitted, then on every change', () async {
    final a = StreamController<int>();
    final b = StreamController<String>();
    final out = <String>[];
    final sub = combineLatest2(a.stream, b.stream, (x, y) => '$x$y').listen(out.add);

    a.add(1);
    await pumpEventQueue();
    expect(out, isEmpty);

    b.add('a');
    await pumpEventQueue();
    a.add(2);
    await pumpEventQueue();
    b.add('b');
    await pumpEventQueue();

    expect(out, ['1a', '2a', '2b']);
    await sub.cancel();
    expect(a.hasListener, isFalse);
    expect(b.hasListener, isFalse);
  });

  test('forwards errors and closes when both sources are done', () async {
    final a = StreamController<int>();
    final b = StreamController<int>();
    final errors = <Object>[];
    final done = Completer<void>();
    combineLatest2(a.stream, b.stream, (x, y) => x + y).listen(
      (_) {},
      onError: errors.add,
      onDone: done.complete,
    );

    a.addError('boom');
    await a.close();
    await b.close();
    await done.future;

    expect(errors, ['boom']);
  });
}
