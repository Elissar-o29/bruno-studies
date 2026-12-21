---
name: new-feature
description: Use when adding a new feature, or a new capability inside an existing feature (subjects, tasks, auth, settings...), so it is built through all Clean Architecture layers in the project's standard order.
---

# Build a feature the Bruno Studies way

Read the Architecture and Data model sections of CLAUDE.md first. Follow these steps in order and don't skip a layer.

## 0. Plan before coding
- List the use cases the feature needs (one per user action, e.g. `AddTask`, `UpdateTaskProgress`).
- List the Firestore paths it reads/writes. If the data model must change, stop and follow the `firestore-change` rules in CLAUDE.md (ask me first).
- Tell me the plan in 3–5 lines (in Arabic) and wait only if something is ambiguous or changes an agreed decision.

## 1. Domain layer — `features/<feature>/domain/` (pure Dart)
- **Entity** in `entities/`: extends `Equatable`, immutable, `const` constructor. Put business logic here (e.g. `Task.status` derived from `progress`, `Subject.progress` as average). No Flutter or Firebase imports.
- **Repository interface** in `repositories/`: abstract class returning `Future<Either<Failure, T>>` or `Stream<Either<Failure, T>>`.
- **Use cases** in `usecases/`: one class per action, extends the base `UseCase<Type, Params>` from `core/usecase/usecase.dart` (or `StreamUseCase` if one exists), a single `call()` method, and a `Params` class extending `Equatable` (use `NoParams` when empty).

## 2. Data layer — `features/<feature>/data/`
- **Model** in `models/`: maps to/from the entity, with `fromFirestore` / `toFirestore`. Timestamps via `Timestamp`. Never expose the model above the data layer.
- **Remote data source** in `datasources/`: abstract class + `...Impl` that talks to Firestore/FirebaseAuth. It **throws** exceptions from `core/error/exceptions.dart`; it never returns `Either`.
- **Repository impl** in `repositories/`: implements the domain interface, calls the data source, **catches** exceptions and returns `Failure`s from `core/error/failures.dart`. Converts models → entities.
- Multi-document writes (e.g. subject + its tasks, delete subject + its tasks) use a single `WriteBatch`.
- All paths are scoped to the signed-in user: `users/{uid}/...`.

## 3. Presentation layer — `features/<feature>/presentation/`
- **State**: one `sealed class` (or a single state with a status enum) extending `Equatable`, covering initial / loading / loaded / error. Error states carry a user-friendly message from `app_strings.dart`.
- **Cubit**: depends on use cases only (never on repositories, data sources or Firebase). Cancel stream subscriptions in `close()`.
- No business logic in the cubit beyond calling use cases and mapping results to states.
- Pages and widgets come later — use the `figma-screen` skill for them.

## 4. Dependency injection — `core/di/injection_container.dart`
- Data source and repository: `registerLazySingleton` (register against the abstract type).
- Use cases: `registerLazySingleton`.
- Cubit: `registerFactory`.

## 5. Tests — mirror the `lib/` path under `test/`
- Entity tests for every computed property (status boundaries 0 / 1–99 / 100, averages, empty lists).
- Use case tests with `mocktail` mocks of the repository (success and failure).
- Cubit tests with `bloc_test` (loading → loaded, loading → error).
- Repository impl tests mocking the data source (exception → Failure).

## 6. Before saying it's done
- `flutter analyze` with zero issues, `flutter test` all green.
- Check the dependency rule: `grep` the domain folder for `package:flutter` or `firebase` imports — there must be none.
- Summarize in Arabic what was added (files per layer) in a few lines.
