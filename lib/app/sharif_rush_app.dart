import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/core/game_status.dart';
import '../game/sharif_rush_game.dart';
import 'game_flow_controller.dart';
import 'game_menu_panel.dart';
import 'run_hud.dart';

class SharifRushApp extends StatefulWidget {
  const SharifRushApp({super.key});

  @override
  State<SharifRushApp> createState() => _SharifRushAppState();
}

class _SharifRushAppState extends State<SharifRushApp> {
  final GameFlowController _flow = GameFlowController();

  // Consume each horizontal gesture at most once.
  static const double _swipeThreshold = 24;
  double _dragDistance = 0;
  bool _swipeConsumed = false;

  void _onDragStart(DragStartDetails details) {
    _dragDistance = 0;
    _swipeConsumed = false;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_flow.status != GameStatus.playing || _swipeConsumed) return;
    _dragDistance += details.delta.dx;
    if (_dragDistance.abs() < _swipeThreshold) return;

    _swipeConsumed = true;
    if (_dragDistance < 0) {
      _flow.game?.moveLeft();
    } else {
      _flow.game?.moveRight();
    }
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sharif Rush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF72C2B0),
          brightness: Brightness.dark,
        ),
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFF202C34),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _flow,
            builder: (context, _) => _buildScreen(),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen() {
    final status = _flow.status;
    if (status == GameStatus.menu) return _mainMenu();

    final game = _flow.game!;
    return Stack(
      fit: StackFit.expand,
      children: [
        // A new game gets a new widget and engine lifecycle; pause/resume
        // retains the existing game instance and component tree.
        RunHud(
          key: ObjectKey(game),
          session: game.session,
          onPause: status == GameStatus.playing ? _flow.pause : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            child: GameWidget<SharifRushGame>(game: game),
          ),
        ),
        if (status == GameStatus.paused) _pauseMenu(),
        if (status == GameStatus.gameOver) _gameOverMenu(game),
      ],
    );
  }

  Widget _mainMenu() {
    return GameMenuPanel(
      title: 'Sharif Rush',
      children: [
        Text(
          'Best score: ${_flow.profile.bestScore}',
          textAlign: TextAlign.center,
        ),
        Text(
          'Total coins: ${_flow.profile.totalCoins}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFF6D55D)),
        ),
        ElevatedButton(onPressed: _flow.start, child: const Text('Play')),
        const Text(
          'Swipe left or right to dodge obstacles and collect items.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _pauseMenu() {
    return GameMenuPanel(
      overlay: true,
      title: 'Paused',
      children: [
        ElevatedButton(onPressed: _flow.resume, child: const Text('Resume')),
        OutlinedButton(onPressed: _flow.restart, child: const Text('Restart')),
        TextButton(
          onPressed: _flow.returnToMenu,
          child: const Text('Main menu'),
        ),
      ],
    );
  }

  Widget _gameOverMenu(SharifRushGame game) {
    return GameMenuPanel(
      overlay: true,
      title: 'Game over',
      children: [
        Text('Final score: ${game.session.score}', textAlign: TextAlign.center),
        Text(
          'Best score: ${_flow.profile.bestScore}',
          textAlign: TextAlign.center,
        ),
        Text(
          'Coins earned: ${game.session.coins}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFF6D55D)),
        ),
        ElevatedButton(
          onPressed: _flow.restart,
          child: const Text('Play again'),
        ),
        OutlinedButton(
          onPressed: _flow.returnToMenu,
          child: const Text('Main menu'),
        ),
      ],
    );
  }
}
