import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/app/game_flow_controller.dart';
import 'package:sharif_rush/game/core/game_status.dart';
import 'package:sharif_rush/game/core/player_profile.dart';

void main() {
  test('Menu starts a new run', () {
    final flow = GameFlowController();
    expect(flow.status, GameStatus.menu);
    expect(flow.game, isNull);

    flow.start();
    expect(flow.status, GameStatus.playing);
    expect(flow.game!.session.lives, 3);
    expect(flow.game!.session.coins, 0);
    flow.dispose();
  });

  test('Pause freezes simulation and resume retains the game', () {
    final flow = GameFlowController()..start();
    final game = flow.game!;
    flow.pause();
    expect(flow.status, GameStatus.paused);
    expect(game.isRunActive, isFalse);
    game.update(1);
    expect(game.session.score, 0);
    game.moveRight();
    expect(game.movement.targetLane, 1);

    flow.resume();
    expect(flow.status, GameStatus.playing);
    expect(flow.game, same(game));
    expect(game.isRunActive, isTrue);
    flow.dispose();
  });

  test('Jump freezes on pause and resets on restart', () {
    final flow = GameFlowController()..start();
    final game = flow.game!;
    flow.pause();
    game.jumpUp();
    expect(game.jump.isJumping, isFalse);

    flow.resume();
    game.jumpUp();
    expect(game.jump.isJumping, isTrue);
    game.jump.update(0.30);
    final height = game.jump.height;
    final chaserHeight = game.jump.chaserHeight;
    flow.pause();
    game.update(1);
    game.jumpUp();
    expect(game.jump.height, height);
    expect(game.jump.chaserHeight, chaserHeight);
    flow.resume();
    expect(flow.game, same(game));
    expect(game.jump.height, height);

    flow.pause();
    flow.restart();
    expect(flow.game!.jump.height, 0);
    expect(flow.game!.jump.chaserHeight, 0);
    expect(flow.game!.jump.canJump, isTrue);
    flow.dispose();
  });

  test('Game over records the run exactly once', () {
    final flow = GameFlowController()..start();
    final session = flow.game!.session;
    session.advance(1, distanceDelta: 1.5);
    session.collect(20);
    for (var i = 0; i < 3; i++) {
      session.tryHit();
      session.advance(1.5);
    }

    expect(flow.status, GameStatus.gameOver);
    expect(flow.profile.bestScore, 150);
    expect(flow.profile.totalCoins, 20);

    flow.returnToMenu();
    expect(flow.status, GameStatus.menu);
    expect(flow.profile.totalCoins, 20);
    expect(flow.game, isNull);
    flow.dispose();
  });

  test('Restart banks the previous run and starts with clean state', () {
    final flow = GameFlowController()..start();
    final oldGame = flow.game!;
    oldGame.session.collect(30);
    oldGame.session.advance(1, distanceDelta: 0.5);

    flow.pause();
    flow.restart();

    expect(flow.status, GameStatus.playing);
    expect(flow.game, isNot(same(oldGame)));
    expect(flow.game!.session.score, 0);
    expect(flow.game!.session.coins, 0);
    expect(flow.game!.session.lives, 3);
    expect(flow.game!.motion.elapsedSeconds, 0);
    expect(flow.profile.totalCoins, 30);
    expect(flow.profile.bestScore, 50);
    flow.dispose();
  });

  test('Back pauses a run without resuming or abandoning it', () {
    final flow = GameFlowController()..start();
    final game = flow.game;

    flow.handleBack();
    expect(flow.status, GameStatus.paused);
    flow.handleBack();
    expect(flow.status, GameStatus.paused);
    expect(flow.game, same(game));
    flow.dispose();
  });

  test('Completed run is persisted exactly once', () async {
    final saved = <PlayerProfile>[];
    final flow = GameFlowController(
      profile: const PlayerProfile(bestScore: 100, totalCoins: 30),
      persistProfile: (profile) async {
        saved.add(profile);
      },
    )..start();
    final session = flow.game!.session;
    session.advance(1, distanceDelta: 2);
    session.collect(20);
    for (var i = 0; i < 3; i++) {
      session.tryHit();
      session.advance(1.5);
    }
    flow.returnToMenu();
    await Future<void>.delayed(Duration.zero);

    expect(saved, hasLength(1));
    expect(saved.single.bestScore, 200);
    expect(saved.single.totalCoins, 50);
    flow.dispose();
  });

  test(
    'Save failure is reported without losing the in-memory results',
    () async {
      final flow = GameFlowController(
        persistProfile: (_) async => throw StateError('storage unavailable'),
      )..start();
      flow.game!.session.collect(15);
      flow.pause();
      flow.returnToMenu();
      await Future<void>.delayed(Duration.zero);

      expect(flow.saveFailed, isTrue);
      expect(flow.profile.totalCoins, 15);
      flow.dispose();
    },
  );

  test('Invalid transitions do not create or replace a run', () {
    final flow = GameFlowController();
    flow.resume();
    flow.restart();
    expect(flow.status, GameStatus.menu);

    flow.start();
    final game = flow.game;
    flow.start();
    flow.resume();
    flow.restart();
    expect(flow.game, same(game));
    expect(flow.status, GameStatus.playing);
    flow.dispose();
  });
}
