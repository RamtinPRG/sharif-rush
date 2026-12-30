import 'package:flutter/services.dart';

import '../game/systems/collision_system.dart';

/// Optional Android sound effects. Gameplay never waits for audio.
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

  static Future<void> stopAll() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {
      // No audio service is available.
    }
  }
}
