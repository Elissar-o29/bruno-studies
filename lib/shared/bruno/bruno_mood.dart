import 'package:equatable/equatable.dart';

/// Bruno's moods, as defined in `assets/rive/bruno.riv`.
enum BrunoMood {
  idle,
  coverEyes,
  thinking,
  happy,
  studying,
  worried,
  sad;

  /// Happy and sad play once, then Bruno goes back to idle by himself.
  bool get isOneShot => this == happy || this == sad;
}

/// A one-off reaction (happy / sad). Pass a new [id] each time it should play
/// again, e.g. after every failed sign-in.
class BrunoReaction extends Equatable {
  const BrunoReaction._(this.mood, this.id);

  /// The reaction after [previous], with a fresh id.
  factory BrunoReaction.next(BrunoMood mood, {BrunoReaction? previous}) {
    assert(mood.isOneShot, 'Only happy and sad are one-shot reactions');
    return BrunoReaction._(mood, (previous?.id ?? 0) + 1);
  }

  final BrunoMood mood;
  final int id;

  @override
  List<Object?> get props => [mood, id];
}
