/// A simulation-time jump independent of rendering and screen dimensions.
/// Height is normalized: ground = 0, apex = 1. The chaser replays the
/// same arc a little later without affecting the player's collision state.
class JumpMotion {
  static const double duration = 0.78;
  static const double landingCooldown = 0.12;
  static const double chaserDelay = 0.24;

  double _time = 0;
  double? _lastStart;
  double? _previousStart;

  bool get isJumping {
    final start = _lastStart;
    return start != null && _time - start < duration;
  }

  bool get canJump {
    final start = _lastStart;
    return start == null || _time - start >= duration + landingCooldown;
  }

  double get height => _heightAt(_time);
  double get chaserHeight => _heightAt(_time - chaserDelay);

  bool tryJump() {
    if (!canJump) return false;
    _previousStart = _lastStart;
    _lastStart = _time;
    return true;
  }

  void update(double dt) {
    if (dt > 0) _time += dt;
  }

  double _heightAt(double time) {
    final last = _lastStart;
    if (last == null) return 0;
    // A new jump may begin while the delayed chaser is still landing
    // from the previous one. Preserve that preceding arc until it ends.
    final start = time >= last ? last : _previousStart;
    if (start == null) return 0;
    final progress = (time - start) / duration;
    if (progress <= 0 || progress >= 1) return 0;
    return 4 * progress * (1 - progress);
  }
}
