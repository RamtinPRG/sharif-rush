import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Temporary state for a single run, independent of rendering and storage.
class RunSession extends ChangeNotifier {
  static const int initialLives = 3;
  static const int pointsPerScreenHeight = 100;
  static const double invulnerabilityDuration = 1.5;

  int _lives = initialLives;
  int _coins = 0;
  double _distance = 0;
  double _invulnerabilityRemaining = 0;

  int get lives => _lives;
  int get coins => _coins;
  double get distance => _distance;
  int get score => (_distance * pointsPerScreenHeight).floor();
  double get invulnerabilityRemaining => _invulnerabilityRemaining;
  bool get isInvulnerable => _invulnerabilityRemaining > 0;
  bool get isGameOver => _lives == 0;

  void advance(double dt, {double distanceDelta = 0}) {
    if (isGameOver) return;
    final previousScore = score;
    _distance += distanceDelta;
    _invulnerabilityRemaining = math.max(0.0, _invulnerabilityRemaining - dt);
    if (score != previousScore) notifyListeners();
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
