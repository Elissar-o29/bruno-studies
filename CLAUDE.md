# Bruno Studies — project rules

Re-read this file at the start of every session. Update it whenever a new decision is made.

## Product
Study planner Flutter app: organize **subjects** and **tasks**, track progress for each.
- Add subjects, add tasks to subjects, view progress, view details of every subject and task.
- **Every task belongs to exactly one subject** — `subjectId` is required, never null.
- Light + dark mode (both designed in Figma).
- Mascot **Bruno**: bear with glasses reading a book. **Bruno = Rive only** (`assets/rive/bruno.riv`, artboard `Artboard 1`, state machine `State Machine 1`) — **no PNGs**. Shown by `BrunoImage(size:, mood:, reaction:)`; a static placeholder appears if the file fails to load, so screens never crash. See "Bruno (Rive)" below.

## Fixed tech decisions (ask the user before changing any)
- Frontend only. **Firebase is the only server piece.** No custom backend, **no Dio / HTTP client**.
- State: **Cubit** (`flutter_bloc`). DI: `get_it`. Errors: `fpdart` `Either<Failure, T>`. Entities: `equatable`.
- Auth: Firebase Auth **Email/Password + email verification**.
- DB: **Cloud Firestore**. **No Firebase Storage** (Spark plan) — never add features that need it.
- Notifications: `flutter_local_notifications` + `timezone`, scheduled on-device. **No FCM.**
- Theme preference (light/dark/system) persisted with `shared_preferences`.
- Navigation: `go_router` with auth redirect: not logged in → startup; logged in but not verified → verify email; else → home.
- Distribution: no Play Store. Release = APK on GitHub + demo video.
- Allowed packages: firebase_core, cloud_firestore, firebase_auth, flutter_bloc, equatable, get_it, fpdart, go_router, shared_preferences, google_fonts, flutter_local_notifications, timezone, rive; dev: mocktail, bloc_test (+ SDK defaults flutter_lints, cupertino_icons). **Ask before adding any other package** and explain why.

## Firebase
- Project `study-planner-1f1c0` (Spark). Apps: Android `com.example.study_planner`, iOS `com.example.studyPlanner` — keep these IDs.
- `lib/firebase_options.dart` and `android/app/google-services.json` are committed (not secrets).
- **Never change the Firebase project** (deploy rules, enable services, delete data) without asking. Rules live in `firestore.rules`; the user publishes them (`firebase deploy --only firestore:rules`).
- `flutterfire` isn't on PATH on this machine: use `dart pub global run flutterfire_cli:flutterfire ...`.

## Data model
```
users/{uid}                          { email, displayName, createdAt }
users/{uid}/subjects/{subjectId}     { name, createdAt }
users/{uid}/tasks/{taskId}           { subjectId, title, progress (0–100 int), createdAt, updatedAt }
```
- Tasks are a flat collection per user (one query for "all my tasks").
- Task progress: int 0–100, + / − buttons step by `AppConstants.progressStep` (10).
- **Task status is derived, never stored**: 0 → To Do, 1–99 → In Progress, 100 → Done.
- **Subject progress** = average of its tasks' progress (0% if no tasks). Subject "completed" = has tasks and all are Done.
- Subject progress is the **rounded** average (int). Header stats come from `StudyStats.fromSubjects(subjects)` (subjects domain).
- New users get `displayName` = email part before `@` (sign-up has no name field; editable later in Profile).
- Add subject: names are trimmed and **blank task rows are skipped**; new tasks start at progress 0.
- While a server timestamp is still pending, models read `createdAt`/`updatedAt` as `DateTime.now()`.
- Header stats: "completed tasks — X tasks from Y" (Done / total); "completed Subjects — X subjects from Y".
- Deleting a subject deletes its tasks in the **same batch write**. Add subject + its N tasks = one batch.
- Security rules: a user can only read/write `users/{their uid}/**`.

## Architecture — Clean Architecture, feature-first
Dependencies point inward: **presentation → domain ← data**. Domain is pure Dart (no Flutter, no Firebase imports). Widgets never call Firebase.
```
lib/
  main.dart, app.dart
  core/ di/ error/ usecase/ router/ theme/ constants/ services/ utils/
  shared/widgets/
  features/<feature>/{domain,data,presentation}/
    domain:       entities/, repositories/ (abstract), usecases/
    data:         models/, datasources/, repositories/ (impl)
    presentation: cubit/, pages/, widgets/
  features: auth, subjects, tasks, home (presentation only), profile, settings
```
- **Entities** hold business logic (`StudyTask.status`, `Subject.progress`). The task entity is **`StudyTask`** (`study_task.dart`) because fpdart already exports a `Task` class. **Models** map Firestore ⇄ entities (`fromFirestore` / `fromMap`, `toEntity()`, write-field helpers); models never leave the data layer.
- `Subject` carries its `tasks` (list of `StudyTask`); `SubjectsRepositoryImpl` combines the subjects and tasks streams (`core/utils/combine_latest.dart`, no rxdart) and attaches each subject's tasks.
- Repository interfaces in domain; implementations in data return `Either<Failure, T>` / `Stream<Either<Failure, T>>`. Data sources throw exceptions (`core/error/exceptions.dart`); repositories convert them to `Failure`s (`core/error/failures.dart`).
- Error helpers: data sources wrap Firebase calls in `firebaseCall` / `firebaseStream` (`core/error/firebase_error_mapper.dart`) → `AuthException` (keeps Firebase `code`) / `ServerException`; repositories use `guardFuture` / `guardStream` (`core/error/error_handler.dart`) → `Failure`. Invalid input → `ValidationFailure(code)` from the use case; the UI maps codes / `AuthFailure.code` to strings in `app_strings.dart`.
- `core/services/user_scope.dart` (`UserScope`) gives data sources `users/{uid}` refs; throws `AuthException(notSignedInCode)` when signed out.
- Auth state stream uses `userChanges()` so a `reload()` that verifies the email also emits (router refresh).
- **One use case per action**, single `call()` (`UseCase` / `StreamUseCase` + `NoParams` in `core/usecase/usecase.dart`).
- **Cubits depend on use cases only** — never repositories or data sources. No business logic in widgets or cubits.
- DI in `core/di/injection_container.dart`: external SDKs, data sources, repositories, use cases → lazy singletons; cubits → factories.
- `ThemeCubit` lives in `core/theme/` and uses the settings use cases (`GetThemeMode`, `SaveThemeMode`); `AppThemeMode` is the pure-Dart domain enum.
- Tests: unit tests for entities, use cases, models (`fromMap`) and repository impls (mocking data sources), with `mocktail`. Data source impls talk to Firebase and aren't unit-tested (no fake Firebase packages). Shared fixtures in `test/helpers/fixtures.dart`. Mirror `lib/` paths under `test/`.

## Design system (Figma page "design system")
Tokens live in `lib/core/theme/`. **Never hard-code colors, sizes or text styles in widgets.**
- `app_colors.dart` — raw tokens: primary `#EC407A`, secondary `#F48FB1`, lightBlue `#81B7D3`, surface `#FFFFFF`, background `#FFF9FB`, dark `#141414`, gray `#78716C`, success `#81C784`, error `#E53935`. Dark mode (derived until Figma dark screenshots arrive): background `#141414`, surface `#1F1F1F`, surfaceHigh `#2A2A2A`, text `#F5F5F4`, secondary text `#A8A29E`; pinks/blue unchanged.
- `app_palette.dart` — `ThemeExtension` for tokens Material has no slot for; read via `context.palette` (lightBlue, success, textSecondary, inputFill = pink field fill, fieldFill = neutral field fill: `AppColors.fieldGray` `#E5E1E2` light / surfaceHigh dark, cardOnPrimary).
- `app_text_styles.dart` — Inter via `google_fonts`. Mapping to `TextTheme`: headlineLarge = H1 32 Bold, headlineMedium = H2 24 SemiBold, titleLarge = H3 20 Medium, bodyLarge = Body 16, bodyMedium = Body Small 14, bodySmall = Caption 12, labelLarge = Button 16 Medium, labelMedium = Button 14 Medium.
- `app_spacing.dart` — 4/8/12/16/24/32 (`xxs…xl`), screen padding 16, card gap 12, section 24, `gapXs…` SizedBoxes.
- `app_radius.dart` — small 8, medium 12, large 20, pill 999 (+ `BorderRadius` constants).
- `app_sizes.dart` — fixed component sizes measured from Figma (button 208×48, icons, Bruno sizes, wave heights, success card). `core/constants/app_assets.dart` — asset paths.
- `app_theme.dart` — `AppTheme.light` / `AppTheme.dark`. Colors: read from `Theme.of(context).colorScheme` (primary, secondary, tertiary = lightBlue, surface, onSurface, error) or `context.palette`.

## Screens (Figma page "UI screens", light + dark each)
Auth: Startup, Create account, Login, Verify email (idle → loading → success card; resend with 30 s cooldown; Verify = `reload()` then check `emailVerified`).
- Routing (`core/router/`): `AppRoutes` (`/` splash, `/startup`, `/login`, `/register`, `/verify-email`, `/home`). The app-level `AuthCubit` (created in `app.dart`, statuses unknown / unauthenticated / unverified / authenticated) drives `refreshListenable`; the rules live in the pure, tested `authRedirect()`. Verified users may stay on `/verify-email` to see the success card; "Continue" calls `AuthCubit.refresh()` then goes home. Startup → login/register uses `push` (system back works); login ↔ register uses `pushReplacement`.
- Auth screens: Login/Register forms use `LoginCubit` / `RegisterCubit` (`AuthFormState`), Verify uses `VerifyEmailCubit` (cooldown starts when "resend email" is tapped, not on page open). Verify's back arrow = log out. Firebase codes → friendly text in `features/auth/presentation/utils/auth_error_messages.dart` (wrong email/password share one message). Password min length `AppConstants.minPasswordLength` (6). Form validators in `auth_validators.dart`.
- Auth layout (`AuthScaffold`): the whole screen scrolls as one piece (wave + back arrow + form, `CustomScrollView` + `SliverFillRemaining`). Login / Create account (designs updated 2026-12-23): Bruno **peeks from behind the Email field** on the right — `AppTextField(peek: FieldPeek(...))` draws him under the field box (field on top, his lower body hidden, paws on its top edge), built by `BrunoFormReactions.brunoPeek(mood)`; same size/position on both screens and themes (dark PNGs are the reference). Measured: ears 127 dp wide, 135 dp above the field → `AppSizes.brunoPeek` 195, box top `brunoPeekAboveField` 148 above the field, `AppSpacing.sm` from its right edge. The field reserves the space above it; its `scrollPadding` top includes `aboveField`, so focusing Email scrolls Bruno into view too. No overlay, no keyboard-driven move, no space reserved at the bottom. Verify email: Bruno (`brunoAuth` 120) in `AuthScaffold.bottom`, `brunoAuthBottomGap` (64) above the safe area. Widget-tested.
- Bruno sizes = the bear's own height: `BrunoImage` crops the artboard's empty margins using `BrunoFrame` (`lib/shared/bruno/bruno_frame.dart`, union of visible pixels over all moods: x 105–484, y 119–598 of 589×785). Startup/Splash `brunoStartup` = 200 (user) with `gapXl` under him. Cover eyes / happy / sad were checked rendered with the lower body hidden behind the field: they look right.
- Live validation (`AuthFormFields`, pure + tested): a field's error shows after the user leaves it, then updates live while typing; confirm password always checks the current password; the Login / Create button is disabled until `canSubmit` (all fields valid). Firebase errors still come from the cubit after pressing. `AppTextField` takes `errorText` / `onChanged` / `onLeave`. `PrimaryButton` disabled = primary at 40% + no shadow.
Main (bottom nav, 4 icon tabs, active = pink with label): Home, Tasks (To Do / In Progress / Done tabs with badges), Subjects, Subject details, Add subject (name + stepper generating N inline-named task rows, one batch), Add task (name, subject dropdown, progress stepper; idle → loading → success with Bruno).
Account: Profile, Settings (theme light/dark/system, notifications toggle + reminder time, log out).

Shared widgets (one per file in `lib/shared/widgets/`): `ProgressRing`, `AppHeader`, `TaskCard`, `SubjectCard`, `StatusTabs`, `AppTextField`, `PrimaryButton` (loading + success), `ProgressStepper`, `WaveHeader`, `BrunoImage`, `AppBottomNav`. Also `app_snack_bar.dart` (`context.showAppSnackBar(msg, isError:)`). `AppTextField` has `neutral` (auth, gray) and `pink` (add subject/task) styles. Built so far: WaveHeader, BrunoImage (Rive), AppTextField (password fields have a show/hide eye in `palette.textSecondary` and report `PasswordFieldState`; always `filled`; optional `peek: FieldPeek` drawn behind the field box), PrimaryButton. Non-widget Bruno logic lives in `lib/shared/bruno/` (`bruno_mood.dart`, `bruno_rig.dart`, `password_privacy.dart`).

## Design references
- **Don't rely on the Figma MCP** (very low call limit). Screens are exported as PNGs to `design/light/<screen>.png` and `design/dark/<screen>.png`. Open the matching image before building a screen; if missing, ask.
- Assets: `assets/images/` (collage header), `assets/rive/`. **Never delete or overwrite files in `design/` or `assets/`.**

## Bruno (Rive)
Inputs of `State Machine 1` (inspected with the runtime and measured with `onStateChanged`; constants in `BrunoRiveSpec`):
| BrunoMood | Input | Behaviour |
|---|---|---|
| idle | `mood = 0` | idle |
| studying | `mood = 1` | studying |
| thinking | `mood = 2` | thinking |
| worried | `mood = 3` | worried |
| coverEyes | `mood = 0`, then `isPassword = true` | covers eyes; `false` → idle |
| happy | `mood = 0`, then fire `success` | plays **once**, returns to idle by itself — never re-fire |
| sad | `mood = 0`, then fire `fail` | plays **once**, returns to idle by itself — never re-fire |
- Safety rules (in `BrunoRig`, unit-tested): set `mood = 0` before `isPassword = true` (cover eyes is ignored unless idle) and before firing `success` / `fail` (otherwise it returns to the old mood). `mood` values 4–8 do nothing.
- Lasting mood → `mood:`; one-off happy/sad → change `mood:` to happy/sad, or pass a new `BrunoReaction.next(...)` as `reaction:` to replay (e.g. every failed sign-in).
- Cover eyes rule lives in ONE place: `PasswordFieldState.coversEyes = focused && obscured`. `BrunoEyes` combines several password fields (keyed per field, so focus-event order doesn't matter). Tapping the eye to show → idle; hide again while focused → covers; losing focus → idle.
- Rive marks state machine inputs deprecated (Data Binding); `bruno.riv`'s view model has 0 properties, so inputs are used, with `ignore_for_file: deprecated_member_use` in `bruno_image.dart`. Rive 0.14 API: `FileLoader.fromAsset(..., riveFactory: Factory.rive)` + `RiveWidgetBuilder` + `RiveWidget`. Import `package:rive/rive.dart` **with a prefix** (`as rive`) — its `Factory`, `File`, `Key` clash with Flutter/dart:io.
- Wired now: startup / login / create account → idle (+ cover eyes on password focus), sign-in / sign-up failure → sad (once), verify email → thinking, verify success → happy (once). Splash + Home placeholder → idle.
- **Plan for later phases (not wired yet; ask before adding other uses):**
  - studying → Add task / Add subject screens
  - thinking → any loading state
  - happy (success) → a task reaches 100%, a task or subject is added
  - sad (fail) → save / delete errors
  - worried → Home / Subjects when overall progress is low (**threshold to be decided with the user**)
- When the design doesn't cover a state (empty, error), propose a design that fits the system and tell the user.

## Code rules
- Null-safe, no deprecated APIs (`Color.withValues(alpha:)`, `CardThemeData`, etc.). `const` constructors.
- Files short and focused — split anything past ~250 lines. One widget per file for shared widgets.
- All user-facing strings in `lib/core/constants/app_strings.dart`; tunables in `app_constants.dart`.
- Every screen: light + dark, loading, empty and error states.
- `flutter analyze` must be clean (no errors/warnings) before a phase is done.

## Workflow with the user
- Work in phases; **stop at the end of each phase**. After each: run `flutter analyze`, summarize in a few lines, list what's needed (assets, screenshots, decisions), give exact test commands.
- **Reply in Arabic** (Syrian dialect fine). Code, comments, file names, commit messages in English.
- User is a UI/UX designer + Flutter dev, newer to Firebase/data layer: explain new concepts (streams, batch writes, rules, redirects) in 2–3 lines.
- Ambiguous + hard to undo → ask one clear question.
- Environment: Windows, PowerShell, VS Code. Give PowerShell commands. Tests on Android emulator/phone; iOS configured but not buildable — skip iOS-only issues.
- Git: **one branch per phase**. At the start of a phase: `git switch main`, `git pull`, then `git switch -c phase-<n>-<topic>` (e.g. `phase-3-auth`). Commit only on that branch — **never commit directly to `main`**. Commit at the end of the phase (and sensible points within), conventional messages like `feat(auth): login and register screens`. Never commit keystores, `key.properties`, `.env`.
- At the end of a phase (finish-phase skill): `git push -u origin <branch>` (only the phase branch; never push `main`, never force-push), then give the user a short PR title + description **in English** to paste on GitHub. **Never merge** — the user merges the PR.

## Phases
1. ✅ Project setup (Firebase, packages, structure, theme, temp check screen)
2. ✅ Domain + data layers for auth, subjects, tasks (+ unit tests)
3. ✅ Auth screens + `AuthCubit` + go_router redirects + friendly Firebase error messages
4. Shared widgets + bottom navigation shell
5. Subjects (page, details, add with N tasks batch, delete)
6. Tasks (tabs page, add task states, +/− progress, delete)
7. Home
8. Profile + Settings + local notifications
9. Bruno moods on the remaining screens per the plan in "Bruno (Rive)" (auth screens already wired in Phase 3; worried threshold to decide with the user)
10. Polish: dark pass, empty states, skeletons, analyze clean, release APK, README

## Notes / open items
- Root contains a pre-existing empty `mm.dart` and `.devcontainer/` from the user — left untouched.
- `HomePage` is a TEMPORARY placeholder (greeting, `ThemeModeSelector`, log out) until Phase 7. `ThemeModeSelector` lives in `features/settings/presentation/widgets/` for reuse in Settings.
- Testing Rive on Windows (`flutter test`): run `dart run rive_native:setup --verbose --clean --platform windows`; the test loader wants the *debug* DLL, which needs Visual Studio's debug C++ runtime (not installed here), so copy `build\rive_native\native\build\windows\bin\lib\release\rive_native.dll` over the `debug` one. Load the .riv in tests with `File.decode(bytes)` (assets aren't bundled for plain tests). App unit tests don't need this (they use a fake `BrunoInputs`).
- **Widget tests never load real Rive**: a widget that pumps `BrunoImage` with the real file crashes `flutter_tester` on Windows (access violation, exit -1073741819). `test/flutter_test_config.dart` sets `BrunoImage.debugBuilder` to `FakeBruno` (`test/helpers/fake_bruno.dart`, takes Bruno's space, paints nothing) for every test. Keep it that way; test the .riv itself off-screen with `File.decode` + `Factory.flutter` in a temporary test.
- `auth_bruno_background_test.dart` renders the auth layout to pixels (light/dark; Login/Create = Bruno's part above the Email field, Verify = bottom Bruno) and fails if anything but the screen background shows there, i.e. no box/card/Material may be wrapped around Bruno. `app_text_field_peek_test.dart` covers the peek (position, reserved space, field drawn on top, taps on the hidden part go to the field).
- **`assets/rive/bruno.riv` is the ONLY copy with working animations** (the user's Rive editor project is older, animations empty) — never overwrite or regenerate it. Its `Artboard 1` background fill (SolidColor → Fill → Artboard, the only `#282828` in the file, byte 4768, not keyed by any animation) was patched to alpha 0 (1 byte, offset 4771 FF→00). Verified off-screen: transparent corners, Bruno's opaque pixels identical, all 7 moods animate identically. Unpatched original: `backup/rive/bruno_original.riv` (SHA256 3541733C…2384).
- `BrunoImage` loads the file itself (`File.asset` in try/catch → `FileLoader.fromFile`), because `FileLoader.fromAsset` leaves an unhandled error when the asset is missing; any failure → placeholder.
- Phase 1's `lib/dev/` check screen was deleted in Phase 3.
- `google_fonts` downloads Inter at runtime; consider bundling the font files in Phase 10 for offline use (asks no new package).
- Android: `minSdk = max(flutter default, 24)`, core library desugaring enabled (needed by flutter_local_notifications).
- Android build needs `compileSdk = 37` in `android/app/build.gradle.kts` and `android.suppressUnsupportedCompileSdk=37` in `android/gradle.properties` — keep both.
- `.gitignore` includes `android/build/` and `android/.kotlin/` (generated; never commit).
- Phase 1 verified on the user's phone (Samsung SM-S906E): Firebase check screen + theme switch work.
- Delete subject = one batch (its tasks + the subject). Firestore batches cap at 500 writes, so a subject with 500+ tasks would fail; fine for this app.
