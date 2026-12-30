import 'dart:math' as math;

import 'package:flutter/foundation.dart';

enum HitOutcome { ignored, shieldBlocked, damaged }

/// Temporary state for a single run, independent of rendering and storage.
class RunSession extends ChangeNotifier {
  static const int initialLives = 3;
  static const int pointsPerScreenHeight = 100;
  static const double invulnerabilityDuration = 1.5;

  int _lives = initialLives;
  int _coins = 0;
  bool _hasShield = false;
  double _distance = 0;
  double _invulnerabilityRemaining = 0;

  int get lives => _lives;
  int get coins => _coins;
  bool get hasShield => _hasShield;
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

  /// A shield is one charge only; picking up another does not stack.
  bool activateShield() {
    if (isGameOver || _hasShield) return false;
    _hasShield = true;
    notifyListeners();
    return true;
  }

  /// Returns true only when this contact actually costs a life.
  bool tryHit() => resolveHit() == HitOutcome.damaged;

  HitOutcome resolveHit() {
    if (isGameOver || isInvulnerable) return HitOutcome.ignored;

    if (_hasShield) {
      _hasShield = false;
      notifyListeners();
      return HitOutcome.shieldBlocked;
    }

    _lives--;
    _invulnerabilityRemaining = isGameOver ? 0 : invulnerabilityDuration;
    notifyListeners();
    return HitOutcome.damaged;
  }

  void collect(int coinValue) {
    if (isGameOver) return;
    _coins += coinValue;
    notifyListeners();
  }
}
