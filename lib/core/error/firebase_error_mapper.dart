import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'exceptions.dart';

/// Data-layer helpers: turn Firebase SDK errors into our own exceptions,
/// so repositories never have to know about Firebase types.
Exception mapFirebaseError(Object error) => switch (error) {
      AuthException() || ServerException() => error as Exception,
      FirebaseAuthException(:final code, :final message) =>
        AuthException(code: code, message: message ?? code),
      FirebaseException(:final code, :final message) =>
        ServerException(message ?? code),
      _ => ServerException(error.toString()),
    };

/// Runs a Firebase call and rethrows any error as an app exception.
Future<T> firebaseCall<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (e) {
    throw mapFirebaseError(e);
  }
}

/// Builds the stream lazily (so a "not signed in" error becomes a stream
/// error, not a crash) and re-emits it with Firebase errors mapped.
Stream<T> firebaseStream<T>(Stream<T> Function() build) {
  final Stream<T> source;
  try {
    source = build();
  } catch (e, st) {
    return Stream<T>.error(mapFirebaseError(e), st);
  }
  return source.transform(
    StreamTransformer<T, T>.fromHandlers(
      handleError: (error, stackTrace, sink) =>
          sink.addError(mapFirebaseError(error), stackTrace),
    ),
  );
}
