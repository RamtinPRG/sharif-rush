import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/core/game_status.dart';
import 'package:sharif_rush/services/music_director.dart';

void main() {
  test(
    'Menu and new run select different tracks without repeated commands',
    () {
      final music = MusicDirector();
      final run = Object();
      expect(
        music.update(status: GameStatus.menu, foreground: true),
        MusicCommand.menu,
      );
      expect(music.update(status: GameStatus.menu, foreground: true), isNull);
      expect(
        music.update(status: GameStatus.playing, foreground: true, run: run),
        MusicCommand.restartGame,
      );
      expect(
        music.update(status: GameStatus.playing, foreground: true, run: run),
        isNull,
      );
    },
  );

  test('Backgrounding and pausing keep the run music paused until resume', () {
    final music = MusicDirector();
    final run = Object();
    music.update(status: GameStatus.playing, foreground: true, run: run);
    expect(
      music.update(status: GameStatus.paused, foreground: false, run: run),
      MusicCommand.pause,
    );
    expect(
      music.update(status: GameStatus.paused, foreground: true, run: run),
      isNull,
    );
    expect(
      music.update(status: GameStatus.playing, foreground: true, run: run),
      MusicCommand.game,
    );
  });

  test('Game over stops playback and restart creates a fresh track', () {
    final music = MusicDirector();
    final run = Object();
    music.update(status: GameStatus.playing, foreground: true, run: run);
    expect(
      music.update(status: GameStatus.gameOver, foreground: true, run: run),
      MusicCommand.stop,
    );
    expect(
      music.update(status: GameStatus.playing, foreground: true, run: Object()),
      MusicCommand.restartGame,
    );
    expect(
      music.update(status: GameStatus.menu, foreground: true),
      MusicCommand.menu,
    );
  });

  test('Restart from pause does not resume the old run track', () {
    final music = MusicDirector();
    final run = Object();
    music.update(status: GameStatus.playing, foreground: true, run: run);
    expect(
      music.update(status: GameStatus.paused, foreground: true, run: run),
      MusicCommand.pause,
    );
    expect(
      music.update(status: GameStatus.playing, foreground: true, run: Object()),
      MusicCommand.restartGame,
    );
  });

  test('Menu music pauses in background and resumes on foreground', () {
    final music = MusicDirector();
    music.update(status: GameStatus.menu, foreground: true);
    expect(
      music.update(status: GameStatus.menu, foreground: false),
      MusicCommand.pause,
    );
    expect(
      music.update(status: GameStatus.menu, foreground: true),
      MusicCommand.menu,
    );
  });
}
