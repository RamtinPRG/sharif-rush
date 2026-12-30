import 'package:flutter/foundation.dart';

import '../game/core/game_status.dart';
import '../game/core/player_profile.dart';
import '../game/sharif_rush_game.dart';

/// Owns the current run and all application-level state transitions.
class GameFlowController extends ChangeNotifier {
  GameFlowController({PlayerProfile profile = const PlayerProfile()})
    : _profile = profile;

  GameStatus _status = GameStatus.menu;
  PlayerProfile _profile;
  SharifRushGame? _game;
  bool _runRecorded = false;

  GameStatus get status => _status;
  PlayerProfile get profile => _profile;
  SharifRushGame? get game => _game;

  void start() {
    if (_status != GameStatus.menu) return;
    _createRun();
  }

  void pause() {
    if (_status != GameStatus.playing) return;
    _game!.pauseRun();
    _status = GameStatus.paused;
    notifyListeners();
  }

  void resume() {
    if (_status != GameStatus.paused) return;
    _status = GameStatus.playing;
    _game!.resumeRun();
    notifyListeners();
  }

  void restart() {
    if (_status != GameStatus.paused && _status != GameStatus.gameOver) return;
    _recordRun();
    _releaseGame();
    _createRun();
  }

  void returnToMenu() {
    if (_status != GameStatus.paused && _status != GameStatus.gameOver) return;
    _recordRun();
    _releaseGame();
    _status = GameStatus.menu;
    notifyListeners();
  }

  void _createRun() {
    _game = SharifRushGame();
    _runRecorded = false;
    _game!.session.addListener(_onSessionChanged);
    _status = GameStatus.playing;
    notifyListeners();
  }

  void _onSessionChanged() {
    if (_status != GameStatus.playing || !_game!.session.isGameOver) return;

    _game!.pauseRun();
    _recordRun();
    _status = GameStatus.gameOver;
    notifyListeners();
  }

  /// Bank coins and update the best score once, including an abandoned run.
  void _recordRun() {
    final game = _game;
    if (game == null || _runRecorded) return;

    _runRecorded = true;
    _profile = _profile.withCompletedRun(
      score: game.session.score,
      coins: game.session.coins,
    );
  }

  void _releaseGame() {
    final game = _game;
    if (game == null) return;

    game.pauseRun();
    game.session.removeListener(_onSessionChanged);
    game.session.dispose();
    _game = null;
  }

  @override
  void dispose() {
    _releaseGame();
    super.dispose();
  }
}
