import '../game/core/game_status.dart';

/// Commands for the independent, optional background music player.
enum MusicCommand { menu, game, restartGame, pause, stop }

/// Selects music from the app state, not from individual widget rebuilds.
/// A paused run resumes its existing track; a new run starts it from zero.
class MusicDirector {
  MusicCommand? _lastMode;
  Object? _run;

  MusicCommand? update({
    required GameStatus status,
    required bool foreground,
    Object? run,
  }) {
    if (status == GameStatus.menu) _run = null;
    final mode = !foreground
        ? MusicCommand.pause
        : switch (status) {
            GameStatus.menu => MusicCommand.menu,
            GameStatus.playing => MusicCommand.game,
            GameStatus.paused => MusicCommand.pause,
            GameStatus.gameOver => MusicCommand.stop,
          };

    if (mode == MusicCommand.game && !identical(run, _run)) {
      _run = run;
      _lastMode = mode;
      return MusicCommand.restartGame;
    }

    if (mode == _lastMode) return null;
    _lastMode = mode;
    return mode;
  }
}
