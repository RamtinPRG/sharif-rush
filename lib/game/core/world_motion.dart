import '../systems/difficulty_system.dart';

/// Shared forward speed, measured in screen heights per second.
class WorldMotion {
  double _elapsedSeconds = 0;

  double get elapsedSeconds => _elapsedSeconds;
  double get speed => DifficultySystem.speedAt(_elapsedSeconds);

  void advance(double dt) {
    _elapsedSeconds += dt;
  }
}
