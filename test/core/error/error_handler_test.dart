import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:study_planner/core/error/error_handler.dart';
import 'package:study_planner/core/error/exceptions.dart';
import 'package:study_planner/core/error/failures.dart';

void main() {
  group('failureFromException', () {
    test('maps each exception to its failure', () {
      expect(
        failureFromException(const AuthException(code: 'wrong-password', message: 'm')),
        const AuthFailure('m', code: 'wrong-password'),
      );
      expect(failureFromException(const ServerException('s')), const ServerFailure('s'));
      expect(failureFromException(const CacheException('c')), const CacheFailure('c'));
      expect(failureFromException(Exception('x')), isA<ServerFailure>());
    });
  });

  group('guardFuture', () {
    test('wraps a value in Right', () async {
      expect(await guardFuture(() async => 5), const Right<Failure, int>(5));
    });

    test('wraps an exception in Left', () async {
      final result = await guardFuture<int>(() => throw const ServerException('down'));
      expect(result, const Left<Failure, int>(ServerFailure('down')));
    });
  });

  group('guardStream', () {
    test('maps values to Right and errors to Left without closing', () async {
      final controller = StreamController<int>();
      final eventsFuture = guardStream(controller.stream).toList();

      controller
        ..add(1)
        ..addError(const ServerException('oops'))
        ..add(2);
      await controller.close();
      final events = await eventsFuture;

      expect(events, [
        const Right<Failure, int>(1),
        const Left<Failure, int>(ServerFailure('oops')),
        const Right<Failure, int>(2),
      ]);
    });
  });
}
