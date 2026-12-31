import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../game/core/player_profile.dart';
import '../game/core/runner_character.dart';

/// Local persistence for permanent player data (not temporary run state).
class ProfileStore {
  ProfileStore(this._preferences);

  static const String storageKey = 'sharif_rush.profile.v1';

  final SharedPreferences _preferences;
  Future<void> _pending = Future<void>.value();

  static Future<ProfileStore> open() async {
    return ProfileStore(await SharedPreferences.getInstance());
  }

  PlayerProfile load() {
    final raw = _preferences.get(storageKey);
    if (raw is! String) return const PlayerProfile();

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const PlayerProfile();
      return PlayerProfile(
        bestScore: _nonNegativeInt(decoded['bestScore']),
        totalCoins: _nonNegativeInt(decoded['totalCoins']),
        unlockedMask: _unlockedMask(decoded['unlockedCharacters']),
        selectedCharacter:
            RunnerCharacter.fromId(decoded['selectedCharacter']) ??
            RunnerCharacter.student,
      );
    } on FormatException {
      return const PlayerProfile();
    }
  }

  static int _nonNegativeInt(Object? value) {
    return value is int && value >= 0 ? value : 0;
  }

  static int _unlockedMask(Object? value) {
    var mask = 1 << RunnerCharacter.student.index;
    if (value is List) {
      for (final id in value) {
        final character = RunnerCharacter.fromId(id);
        if (character != null) mask |= 1 << character.index;
      }
    }
    return mask;
  }

  Future<void> save(PlayerProfile profile) {
    // One encoded record prevents mixing the score and coins from
    // different runs. Serialize writes so the latest snapshot wins.
    final payload = jsonEncode({
      'bestScore': profile.bestScore,
      'totalCoins': profile.totalCoins,
      'unlockedCharacters': [
        for (final character in profile.unlockedCharacters) character.id,
      ],
      'selectedCharacter': profile.selectedCharacter.id,
    });

    final write = _pending.then<void>((_) async {
      final success = await _preferences.setString(storageKey, payload);
      if (!success) throw StateError('Could not save player profile.');
    });

    // A failed write must not prevent later attempts from being queued.
    _pending = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
