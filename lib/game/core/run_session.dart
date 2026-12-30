import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Temporary state for a single run, independent of rendering and storage.
class RunSession extends ChangeNotifier {
  static const int initialLives = 3;
  static const double invulnerabilityDuration = 1.5;

  int _lives = initialLives;
  int _coins = 0;
  double _invulnerabilityRemaining = 0;

  int get lives => _lives;
  int get coins => _coins;
  double get invulnerabilityRemaining => _invulnerabilityRemaining;
  bool get isInvulnerable => _invulnerabilityRemaining > 0;
  bool get isGameOver => _lives == 0;

  void advance(double dt) {
    _invulnerabilityRemaining = math.max(0.0, _invulnerabilityRemaining - dt);
  }

  /// Returns true only when this contact actually costs a life.
  bool tryHit() {
    if (isGameOver || isInvulnerable) return false;

    _lives--;
    _invulnerabilityRemaining = isGameOver ? 0 : invulnerabilityDuration;
    notifyListeners();
    return true;
  }

  void collect(int coinValue) {
    if (isGameOver) return;
    _coins += coinValue;
    notifyListeners();
  }
}
