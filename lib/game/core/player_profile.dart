import 'dart:math' as math;

import 'runner_character.dart';

/// Permanent player data. A bit mask provides immutable ownership state;
/// profile storage uses stable character IDs rather than enum indexes.
class PlayerProfile {
  const PlayerProfile({
    this.bestScore = 0,
    this.totalCoins = 0,
    int unlockedMask = 1,
    RunnerCharacter selectedCharacter = RunnerCharacter.student,
  }) : _unlockedMask = unlockedMask,
       _selectedCharacter = selectedCharacter;

  final int bestScore;
  final int totalCoins;
  final int _unlockedMask;
  final RunnerCharacter _selectedCharacter;

  bool owns(RunnerCharacter character) =>
      character.isDefault || (_unlockedMask & (1 << character.index)) != 0;

  RunnerCharacter get selectedCharacter =>
      owns(_selectedCharacter) ? _selectedCharacter : RunnerCharacter.student;

  Iterable<RunnerCharacter> get unlockedCharacters =>
      RunnerCharacter.values.where(owns);

  PlayerProfile withCompletedRun({required int score, required int coins}) {
    return PlayerProfile(
      bestScore: math.max(bestScore, score),
      totalCoins: totalCoins + coins,
      unlockedMask: _unlockedMask,
      selectedCharacter: selectedCharacter,
    );
  }

  /// Purchase once and equip immediately. Insufficient funds or already
  /// owning the character cannot deduct coins.
  PlayerProfile? purchaseCharacter(RunnerCharacter character) {
    if (owns(character) || totalCoins < character.price) return null;
    return PlayerProfile(
      bestScore: bestScore,
      totalCoins: totalCoins - character.price,
      unlockedMask: _unlockedMask | (1 << character.index),
      selectedCharacter: character,
    );
  }

  /// Equipping a previously bought character is always free.
  PlayerProfile? equipCharacter(RunnerCharacter character) {
    if (!owns(character) || selectedCharacter == character) return null;
    return PlayerProfile(
      bestScore: bestScore,
      totalCoins: totalCoins,
      unlockedMask: _unlockedMask,
      selectedCharacter: character,
    );
  }
}
