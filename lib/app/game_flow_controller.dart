import 'dart:async';

import 'package:flutter/foundation.dart';

import '../game/core/game_status.dart';
import '../game/core/player_profile.dart';
import '../game/core/runner_character.dart';
import '../game/sharif_rush_game.dart';

/// Owns the current run and all application-level state transitions.
class GameFlowController extends ChangeNotifier {
  GameFlowController({
    this._profile = const PlayerProfile(),
    this._persistProfile,
    bool storageUnavailable = false,
  }) : _saveFailed = storageUnavailable;

  GameStatus _status = GameStatus.menu;
  PlayerProfile _profile;
  SharifRushGame? _game;
  bool _runRecorded = false;
  final Future<void> Function(PlayerProfile)? _persistProfile;
  bool _saveFailed;
  bool _disposed = false;

  GameStatus get status => _status;
  PlayerProfile get profile => _profile;
  SharifRushGame? get game => _game;
  bool get saveFailed => _saveFailed;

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

  void handleBack() {
    switch (_status) {
      case GameStatus.playing:
        pause();
        return;
      case GameStatus.gameOver:
        returnToMenu();
        return;
      case GameStatus.paused:
      case GameStatus.menu:
        // Never resume or surrender an active run from a Back press.
        return;
    }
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

  bool purchaseCharacter(RunnerCharacter character) {
    if (_status != GameStatus.menu) return false;
    final updated = _profile.purchaseCharacter(character);
    if (updated == null) return false;
    _profile = updated;
    _persistCurrentProfile();
    notifyListeners();
    return true;
  }

  bool equipCharacter(RunnerCharacter character) {
    if (_status != GameStatus.menu) return false;
    final updated = _profile.equipCharacter(character);
    if (updated == null) return false;
    _profile = updated;
    _persistCurrentProfile();
    notifyListeners();
    return true;
  }

  void _createRun() {
    _game = SharifRushGame(character: _profile.selectedCharacter);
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
    _persistCurrentProfile();
  }

  void _persistCurrentProfile() {
    final persist = _persistProfile;
    if (persist != null) unawaited(_saveProfile(persist, _profile));
  }

  Future<void> _saveProfile(
    Future<void> Function(PlayerProfile) persist,
    PlayerProfile snapshot,
  ) async {
    var failed = false;
    try {
      await persist(snapshot);
    } catch (error) {
      debugPrint('Profile save failed: $error');
      failed = true;
    }

    if (_disposed || _saveFailed == failed) return;
    _saveFailed = failed;
    notifyListeners();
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
    _disposed = true;
    _releaseGame();
    super.dispose();
  }
}
