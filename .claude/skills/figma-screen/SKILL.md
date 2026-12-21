---
name: figma-screen
description: Use when building or changing any screen, page or visible widget, so it matches the Figma export in design/ and the project's theme, in both light and dark mode.
---

# Build a screen from the design

## 1. Look at the design first
- Open the matching images: `design/light/<screen>.png` and `design/dark/<screen>.png`.
- If either image is missing, **stop and ask me to export it**. Don't use the Figma MCP (my plan's call limit is very low) and don't guess the layout.
- Describe the screen to yourself before coding: sections top to bottom, which parts are shared widgets, which states the screen has.

## 2. Reuse before you create
- Check `lib/shared/widgets/` and the feature's `presentation/widgets/` first (ProgressRing, AppHeader, TaskCard, SubjectCard, StatusTabs, AppTextField, PrimaryButton, ProgressStepper, WaveHeader, BrunoImage, AppBottomNav).
- If a widget is used on 2+ screens, it belongs in `shared/widgets/` (one widget per file).
- If an existing widget almost fits, extend it with a parameter rather than copying it.

## 3. Use the design system — no hard-coded values
- Colors: `Theme.of(context).colorScheme` / `AppColors` only. No `Color(0x...)` in widgets (except per-subject colors from data).
- Text: `AppTextStyles` / `textTheme` (Inter). Sizes from the design system (32 / 24 / 20 / 16 / 14 / 12).
- Spacing: `AppSpacing` (4 / 8 / 12 / 16 / 24 / 32). Screen horizontal padding 16, card spacing 12–16, section spacing 24.
- Radius: `AppRadius` (8 / 12 / 20 / pill 999).
- If the design uses a value that isn't in the system, ask me whether to add a token or snap to the nearest one.

## 4. Every screen handles every state
- **Loading**: skeleton or spinner that fits the layout (buttons show loading inside the button, like the Figma add-task / verify states).
- **Empty**: friendly message, ideally with Bruno, and the main action (e.g. "add subject"). If the design has no empty state, propose one that fits the system and tell me.
- **Error**: readable message from `app_strings.dart` + retry when it makes sense.
- **Success** feedback where the design shows it (e.g. task added → Bruno + check).

## 5. Light and dark
- Build with theme colors so dark mode works automatically, then compare against the dark PNG.
- Check text contrast on pink cards and on the light-blue header in both modes.

## 6. Code rules for UI
- Pages are thin: `BlocBuilder` / `BlocListener` + layout. No business logic, no Firebase, no calculations (progress/status come from entities).
- `const` constructors everywhere possible; extract big `build` methods into private widgets in the same file or new files (keep files under ~250 lines).
- All strings from `app_strings.dart`.
- Navigation through `go_router` routes defined in `core/router/app_router.dart`.

## 7. Check before saying it's done
- `flutter analyze` clean.
- Tell me exactly which screen/route to open and what to try (each state, both themes) on the emulator.
- List any difference from the design you made on purpose and why.
