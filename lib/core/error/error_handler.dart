import 'dart:async';

import 'package:fpdart/fpdart.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Converts a data-layer exception into a domain [Failure].
/// Used by every repository so the mapping lives in one place.
Failure failureFromException(Object error) => switch (error) {
      AuthException(:final code, :final message) =>
        AuthFailure(message, code: code),
      ServerException(:final message) => ServerFailure(message),
      CacheException(:final message) => CacheFailure(message),
      _ => ServerFailure(error.toString()),
    };

/// Runs [action] and wraps the result: value → `Right`, exception → `Left`.
Future<Either<Failure, T>> guardFuture<T>(Future<T> Function() action) async {
  try {
    return Right(await action());
  } on Exception catch (e) {
    return Left(failureFromException(e));
  }
}

/// Wraps every event of [source]: value → `Right`, error → `Left`.
Stream<Either<Failure, T>> guardStream<T>(Stream<T> source) =>
    source.transform(
      StreamTransformer<T, Either<Failure, T>>.fromHandlers(
        handleData: (value, sink) => sink.add(Right(value)),
        handleError: (error, _, sink) =>
            sink.add(Left(failureFromException(error))),
      ),
    );
