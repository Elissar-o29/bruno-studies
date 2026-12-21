---
name: bug-hunt
description: Use when I ask to look for bugs, review the app for problems, or before finishing a phase - to find real bugs in Bruno Studies, prove them, and report them without fixing anything.
---

# Hunt for bugs (report, don't fix)

Goal: find **real** bugs, prove each one, and give me a ranked list. **Do not change any code in `lib/`** during the hunt. I decide what gets fixed.

## 0. Scope
- If I name a feature or phase, hunt only there. Otherwise hunt the whole app.
- Re-read CLAUDE.md (data model, rules, architecture) — a bug is anything that breaks those rules or the design, not only crashes.

## 1. Automatic checks first
- `flutter analyze` — note every warning, not only errors.
- `flutter test` — note every failing test.
- Search the code for risky patterns:
  - `context.` used after an `await` without a `mounted` / `context.mounted` check
  - `StreamSubscription` / controllers created but never cancelled or closed
  - `emit(` that can run after the cubit is closed (inside async callbacks / stream listeners)
  - `!` null-assertions on data that comes from Firestore or user input
  - hard-coded `Color(0x...)`, font sizes or strings in widgets
  - `catch (e) {}` or catches that swallow errors silently
  - `print(` / `debugPrint(` left in code
  - domain files importing `package:flutter` or `firebase`

## 2. Logic checklist (this app specifically)
Check each one by reading the code **and** writing a small test when possible:
- **Task status boundaries:** progress 0 → To Do, 1 and 99 → In Progress, 100 → Done.
- **Progress limits:** pressing + at 100 or − at 0 never goes outside 0–100. Step size comes from the constant, not a magic number.
- **Subject progress:** average is correct; subject with **no tasks** gives 0% (no division by zero, no NaN).
- **Counts in headers:** "X tasks from Y" and "X subjects from Y" match the real data, including empty lists.
- **Task ↔ subject rule:** a task can never be saved without `subjectId`, and never points to a deleted subject.
- **Delete subject:** its tasks are deleted in the same batch (no orphan tasks).
- **Add subject with N tasks:** creates exactly N tasks; N = 0 works; empty task names are handled.
- **Double taps:** pressing "Done"/"Create"/"Login" twice quickly doesn't create duplicates or send two requests.
- **Dates/time zones:** reminders and due dates don't shift by hours (local vs UTC).

## 3. Firebase & auth checklist
- Every Firestore path is under `users/{currentUid}/...`. No query reads another user's data.
- `firestore.rules` only allow `request.auth.uid == uid` for `users/{uid}/**`. Look for rules that are too open.
- **Logout:** all Firestore streams are cancelled; the next user doesn't see the previous user's data.
- **No internet / slow internet:** loading never hangs forever; errors show a message, not a crash or empty screen.
- **Auth errors:** wrong password, user not found, email already used, weak password, too many requests → friendly message each.
- **Email verification:** unverified user can't reach the main app; "resend" respects the 30-second cooldown; no redirect loop between login ↔ verify ↔ home.

## 3b. Firestore data & cost checklist
- **Server timestamps:** fields written with `FieldValue.serverTimestamp()` are `null` in the first local snapshot. Any `as Timestamp` / `.toDate()` without a null check will crash. Check every model's `fromFirestore`.
- **Fast taps on + / −:** progress must not be computed as "read old value, add 10, write". Five quick taps must end at the right value — use `FieldValue.increment` with clamping, or a transaction. Write a test or try it on the device.
- **Missing indexes:** any query combining `where` + `orderBy` on different fields (or several `where`s) needs a composite index and fails only at runtime. List such queries and tell me which indexes to create in the console (with the link from the error if you can trigger it).
- **Too many reads:** streams/queries must not be created inside `build()` or recreated on every rebuild. Queries are limited to the current user and don't listen to more data than the screen needs.
- **Rules validate data, not only ownership:** `progress` is an int between 0 and 100, `subjectId` is required on tasks, `name`/`title` are non-empty strings with a reasonable max length. Report rules that accept bad data.
- **Offline:** with internet off, adding/editing still behaves sensibly (pending writes, no endless spinner), and data syncs when it's back.
- **Batch limit:** a single `WriteBatch` holds at most 500 operations — check delete-subject / add-subject-with-N-tasks can't exceed it.

## 3c. Notifications checklist (once reminders exist — Phase 8+)
- **Android 13+:** notification permission is requested; if denied, the app keeps working and tells the user reminders are off.
- **Exact alarms (Android 12+):** reminders use the right schedule mode; if exact alarms aren't allowed, they still fire (inexact) instead of failing silently.
- **Reboot:** scheduled reminders survive a phone restart (boot receiver / rescheduling on app start).
- **Delete / complete a task:** its reminder is cancelled. Changing the reminder time cancels the old one.
- **Past times:** scheduling a reminder in the past doesn't throw.
- **Time zone:** `timezone` is initialized with the device's local zone; reminders fire at the time the user picked.

## 3d. App lifecycle & navigation checklist
- **Android back button:** after login, back doesn't return to login/verify screens; on the home tab, back exits the app instead of going to an auth screen.
- **Background / resume:** leaving the app for a while and coming back doesn't leave screens stuck on loading or showing stale data. Also test after Android kills the app in the background.
- **`emailVerified` is stale** until `user.reload()` — check verification is read after a reload.
- **Sensitive account changes** (email, password) handle `requires-recent-login` by asking the user to sign in again instead of failing.

## 3e. Input & text checklist
- Email is trimmed before sign-in/sign-up (spaces before/after don't cause "invalid email").
- Password and confirm-password mismatch is caught before calling Firebase.
- **Arabic and mixed Arabic/English names** render correctly (direction, alignment) in cards, headers and dropdowns.
- Emoji and very long names (50+ characters) don't break layouts or Firestore rules.
- Empty or whitespace-only names are rejected.

## 4. UI checklist
- Compare each built screen with `design/light/<name>.png` and `design/dark/<name>.png`. List visible differences.
- **Dark mode:** no text or icon that's invisible or low-contrast on dark backgrounds.
- **Long text:** very long subject/task names don't overflow (yellow-black stripes) or break layouts.
- **Small screen:** no overflow on a small phone or with large system font size.
- **Empty / loading / error states** exist on every screen that loads data.
- Keyboard doesn't cover the input or the main button on forms.
- Tap targets (e.g. + / − on task cards, icons in headers) are at least 48×48.
- Big images (collage header, Bruno PNGs) are reasonably sized and don't cause jank on first load.

## 4b. Release-build checklist (bugs that only appear in the APK)
- `android/app/src/main/AndroidManifest.xml` (the **main** one, not debug) has `<uses-permission android:name="android.permission.INTERNET"/>`. Without it the release APK can't reach Firebase while debug works fine.
- Every asset used in code (images, Rive file, fonts) is declared in `pubspec.yaml`.
- Build `flutter build apk --release` and, if a device is connected, install it (`flutter install --release` or `adb install`) and run the main flows. Watch `adb logcat` for crashes.
- If R8/minify is enabled, check nothing breaks (Firebase, Rive, notifications); report any missing keep rules.
- App name, icon and version shown on the phone are correct.

## 5. Run it when possible
- If a device/emulator is connected, run the app (`flutter run`) and try the main flows: sign up → verify → add subject with tasks → change progress → delete task → delete subject → toggle theme → log out → log in as another user.
- Watch the console for exceptions, overflow warnings and `setState() called after dispose`.

## 6. Prove before reporting
- A bug only goes in the report if you can show it: a failing test, an analyzer warning, a log line, or exact steps that reproduce it.
- Suspicions you couldn't prove go in a separate "to check" list — don't mix them with real bugs.
- Keep any new tests that expose bugs in `test/` (they will pass once fixed). Don't commit anything.

## 7. Report to me (in Arabic)
A table sorted by severity:

| # | Severity | Where (file:line or screen) | What happens | How to reproduce | Suggested fix (1 line) |

Severity:
- 🔴 **Critical** — crash, data loss, another user's data visible, security hole
- 🟠 **High** — wrong data/progress, broken main flow
- 🟡 **Medium** — wrong state shown, bad error handling, dark-mode/overflow problems
- 🟢 **Low** — code quality, small visual differences from the design

Then:
- "To check" list (unproven suspicions).
- What you could **not** test (e.g. no device connected).

## 8. Stop
Wait for me to choose which bugs to fix. When I do, fix them one by one, re-run the related tests after each fix, then use the `finish-phase` skill.
