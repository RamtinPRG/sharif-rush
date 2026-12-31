import 'package:flutter/services.dart';

import '../game/systems/collision_system.dart';
import 'music_director.dart';

/// Optional Android audio. Gameplay never waits for effects or music.
class GameAudio {
  static const _channel = MethodChannel('sharif_rush/sfx');

  static Future<void> play(CollisionFeedback feedback) async {
    final sound = switch (feedback) {
      CollisionFeedback.coin => 'coin',
      CollisionFeedback.damage => 'damage',
      CollisionFeedback.shieldPickup ||
      CollisionFeedback.shieldBlocked => 'shield',
    };
    try {
      await _channel.invokeMethod<void>('play', sound);
    } catch (_) {
      // Audio is optional, including on unsupported platforms or tests.
    }
  }

  /// Background music has a separate transport from the short effects.
  static Future<void> music(MusicCommand command) async {
    try {
      await _channel.invokeMethod<void>('music', command.name);
    } catch (_) {
      // Music is optional, including on unsupported platforms or tests.
    }
  }

  /// Stop transient effects without resetting the paused music position.
  static Future<void> stopAll() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {
      // No audio service is available.
    }
  }
}
