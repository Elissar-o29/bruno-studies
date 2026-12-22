import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/bruno_image.dart';
import '../../../../shared/widgets/wave_header.dart';
import 'auth_floating_bruno.dart';

/// Shared layout of Login / Create account / Verify email:
/// pinned wave header with back arrow → title + subtitle → [children] → Bruno.
///
/// The form scrolls under the header. Bruno sits at the bottom of the content
/// (as in the design) and glides up beside the title while the keyboard is
/// open, so he stays visible while typing (see [AuthFloatingBruno]).
class AuthScaffold extends StatefulWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.onBack,
    this.brunoMood = BrunoMood.idle,
    this.brunoReaction,
  });

  final String title;
  final Widget subtitle;
  final List<Widget> children;
  final VoidCallback onBack;
  final BrunoMood brunoMood;
  final BrunoReaction? brunoReaction;

  @override
  State<AuthScaffold> createState() => _AuthScaffoldState();
}

class _AuthScaffoldState extends State<AuthScaffold>
    with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();

  /// Title + subtitle; Bruno lines up beside it while the keyboard is open.
  final GlobalKey _titleKey = GlobalKey();
  final GlobalKey _contentKey = GlobalKey();

  /// Bumped when the scroll content changes size (Bruno's bottom spot moves).
  final ValueNotifier<int> _contentChanged = ValueNotifier(0);

  late final AnimationController _keyboard = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  late final CurvedAnimation _keyboardCurve = CurvedAnimation(
    parent: _keyboard,
    curve: Curves.easeInOutCubic,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    keyboardOpen ? _keyboard.forward() : _keyboard.reverse();
  }

  @override
  void dispose() {
    _keyboardCurve.dispose();
    _keyboard.dispose();
    _scroll.dispose();
    _contentChanged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            Positioned.fill(
              child: NotificationListener<ScrollMetricsNotification>(
                onNotification: (_) {
                  _contentChanged.value++;
                  return false;
                },
                child: CustomScrollView(
                  controller: _scroll,
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        key: _contentKey,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: AppSizes.authWaveHeight),
                          AppSpacing.gapLg,
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Column(
                                  key: _titleKey,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      widget.title,
                                      style: textTheme.headlineLarge,
                                    ),
                                    AppSpacing.gapXxs,
                                    DefaultTextStyle.merge(
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: context.palette.textSecondary,
                                      ),
                                      child: widget.subtitle,
                                    ),
                                  ],
                                ),
                                AppSpacing.gapXl,
                                ...widget.children,
                              ],
                            ),
                          ),
                          const Spacer(),
                          AppSpacing.gapLg,
                          // Bruno's spot when the keyboard is closed; he is
                          // drawn by the overlay below.
                          const SizedBox(height: AppSizes.brunoAuth),
                          const SafeArea(
                            top: false,
                            child: SizedBox(
                              height: AppSizes.brunoAuthBottomGap,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: WaveHeader(
                height: AppSizes.authWaveHeight,
                child: SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: IconButton(
                        tooltip: AppStrings.back,
                        iconSize: AppSizes.iconLg,
                        color: context.palette.cardOnPrimary,
                        icon: const Icon(Icons.arrow_back),
                        onPressed: widget.onBack,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AuthFloatingBruno(
              area: box.biggest,
              progress: _keyboardCurve,
              scroll: _scroll,
              contentKey: _contentKey,
              titleKey: _titleKey,
              contentChanged: _contentChanged,
              mood: widget.brunoMood,
              reaction: widget.brunoReaction,
            ),
          ],
        ),
      ),
    );
  }
}
