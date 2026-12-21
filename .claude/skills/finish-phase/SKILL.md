---
name: finish-phase
description: Use when a development phase (or a big step inside one) is finished, before reporting back - to verify the code, update CLAUDE.md, commit and give me a clear summary.
---

# Finish a phase

Do these steps in order. Don't report a phase as done until steps 1–3 pass.

## 1. Verify
- `flutter analyze` → zero errors, zero warnings. Fix them; don't silence lints unless you tell me why.
- `flutter test` → all green.
- If the phase touched the build (packages, Gradle, Android config): `flutter build apk --debug` succeeds.
- Quick self-review of the diff (`git diff --stat`, then skim): no leftover debug prints, no commented-out code, no hard-coded colors/strings, no domain-layer imports of Flutter/Firebase.

## 2. Update CLAUDE.md
- Mark the phase ✅ in the Phases list.
- Add any new decision we made to the right section (or to "Notes / open items").
- Remove notes that are no longer true.

## 3. Commit
- Stage only project files. Never commit keystores, `key.properties`, `.env`, or anything in `build/`.
- Conventional message, e.g. `feat(subjects): add subject page and add-subject flow`. Use several commits if the phase has clearly separate parts.
- **Never push** unless I ask.

## 4. Report to me (in Arabic, short)
1. **What's done** — max 5 lines, by feature, not by file.
2. **How to test** — exact PowerShell commands and what to tap on the emulator (both light and dark mode).
3. **What I need from you** — assets, design exports, decisions, Firebase console steps (e.g. publishing `firestore.rules`). Write "nothing" if there's nothing.
4. **Next phase** — one line on what comes next.

## 5. Stop
Wait for me to confirm before starting the next phase.
