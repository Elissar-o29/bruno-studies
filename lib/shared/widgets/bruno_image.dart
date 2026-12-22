import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../bruno/bruno_frame.dart';
import '../bruno/bruno_mood.dart';
import '../bruno/bruno_rig.dart';

export '../bruno/bruno_mood.dart';

/// Bruno the bear, animated from `assets/rive/bruno.riv`.
///
/// [size] is the bear's own height (the artboard's empty margins are cropped,
/// see [BrunoFrame]); he is centered in a [size] × [size] box.
///
/// [mood] is the lasting mood; changing it to happy / sad plays that once.
/// [reaction] replays happy / sad every time a new one is passed.
/// If the Rive file can't load, a static placeholder is shown instead.
class BrunoImage extends StatefulWidget {
  const BrunoImage({
    super.key,
    required this.size,
    this.mood = BrunoMood.idle,
    this.reaction,
  });

  final double size;
  final BrunoMood mood;
  final BrunoReaction? reaction;

  /// Tests only: when set, Bruno is built by this instead of Rive, so widget
  /// tests never load the native Rive library (it crashes the Windows test
  /// host). Set for every test in `test/flutter_test_config.dart`.
  @visibleForTesting
  static WidgetBuilder? debugBuilder;

  @override
  State<BrunoImage> createState() => _BrunoImageState();
}

class _BrunoImageState extends State<BrunoImage> {
  rive.FileLoader? _loader;
  BrunoRig? _rig;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (BrunoImage.debugBuilder == null) _load();
  }

  /// Loads the file ourselves so any failure (missing asset, bad file, native
  /// library unavailable) just means "show the placeholder" — nothing thrown.
  Future<void> _load() async {
    try {
      final factory = rive.Factory.rive;
      final file = await rive.File.asset(
        AppAssets.brunoRive,
        riveFactory: factory,
      );
      if (file == null) throw StateError('bruno.riv could not be decoded');
      if (!mounted) {
        file.dispose();
        return;
      }
      setState(
        () => _loader = rive.FileLoader.fromFile(file, riveFactory: factory),
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(BrunoImage old) {
    super.didUpdateWidget(old);
    final rig = _rig;
    if (rig == null) return;
    if (widget.mood != old.mood) rig.apply(widget.mood);
    final reaction = widget.reaction;
    if (reaction != null && reaction != old.reaction) rig.react(reaction.mood);
  }

  @override
  void dispose() {
    _loader?.dispose();
    super.dispose();
  }

  void _onLoaded(rive.RiveLoaded loaded) {
    _rig = BrunoRig(_StateMachineInputs(loaded.controller.stateMachine))
      ..apply(widget.mood);
  }

  @override
  Widget build(BuildContext context) {
    final loader = _loader;
    final debugBuilder = BrunoImage.debugBuilder;
    return Semantics(
      label: AppStrings.brunoSemantics,
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: debugBuilder != null
            ? debugBuilder(context)
            : _failed
            ? const _Placeholder()
            : loader == null
            ? const SizedBox.shrink() // loading
            : rive.RiveWidgetBuilder(
                fileLoader: loader,
                artboardSelector: const rive.ArtboardNamed(
                  BrunoRiveSpec.artboard,
                ),
                stateMachineSelector: const rive.StateMachineNamed(
                  BrunoRiveSpec.stateMachine,
                ),
                onLoaded: _onLoaded,
                builder: (context, state) => switch (state) {
                  rive.RiveLoading() => const SizedBox.shrink(),
                  rive.RiveFailed() => const _Placeholder(),
                  rive.RiveLoaded(:final controller) => _Cropped(
                    size: widget.size,
                    child: rive.RiveWidget(
                      controller: controller,
                      fit: rive.Fit.contain,
                    ),
                  ),
                },
              ),
      ),
    );
  }
}

/// Scales the whole artboard so the bear ([BrunoFrame]) is [size] tall and
/// centered in the [size] × [size] box; the empty artboard margins fall
/// outside the box (transparent, not clipped, so no frame gets cut).
class _Cropped extends StatelessWidget {
  const _Cropped({required this.size, required this.child});

  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = size / BrunoFrame.height;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: (size - BrunoFrame.width * scale) / 2 - BrunoFrame.left * scale,
          top: -BrunoFrame.top * scale,
          width: BrunoFrame.artboardWidth * scale,
          height: BrunoFrame.artboardHeight * scale,
          child: child,
        ),
      ],
    );
  }
}

/// Talks to the real Rive state machine. Missing inputs are skipped.
///
/// Rive marks state machine inputs as deprecated in favour of Data Binding,
/// but bruno.riv has no view model properties, so inputs are the only way to
/// drive it. Switch to Data Binding if a future export adds properties.
// ignore_for_file: deprecated_member_use
class _StateMachineInputs implements BrunoInputs {
  _StateMachineInputs(rive.StateMachine sm)
    : _mood = sm.number(BrunoRiveSpec.moodInput),
      _isPassword = sm.boolean(BrunoRiveSpec.isPasswordInput),
      _success = sm.trigger(BrunoRiveSpec.successTrigger),
      _fail = sm.trigger(BrunoRiveSpec.failTrigger);

  final rive.NumberInput? _mood;
  final rive.BooleanInput? _isPassword;
  final rive.TriggerInput? _success;
  final rive.TriggerInput? _fail;

  @override
  set mood(double value) => _mood?.value = value;

  @override
  set isPassword(bool value) => _isPassword?.value = value;

  @override
  void fireSuccess() => _success?.fire();

  @override
  void fireFail() => _fail?.fire();
}

/// Shown when the Rive file fails to load, so the screen never breaks.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.secondary.withValues(alpha: 0.35),
        ),
        child: Icon(
          Icons.menu_book_rounded,
          size: constraints.biggest.shortestSide * 0.45,
          color: scheme.primary,
        ),
      ),
    );
  }
}
