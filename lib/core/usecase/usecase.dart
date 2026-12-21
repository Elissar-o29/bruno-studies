import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../error/failures.dart';

/// A single business action. Every use case exposes exactly one `call()`.
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// A use case that emits a live stream of results (e.g. Firestore snapshots).
abstract interface class StreamUseCase<T, Params> {
  Stream<Either<Failure, T>> call(Params params);
}

/// Use when a use case needs no input.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
