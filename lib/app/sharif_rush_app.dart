import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/core/game_status.dart';
import '../game/core/player_profile.dart';
import '../game/sharif_rush_game.dart';
import '../services/profile_store.dart';
import 'game_flow_controller.dart';
import 'game_menu_panel.dart';
import 'run_hud.dart';

class SharifRushApp extends StatefulWidget {
  const SharifRushApp({
    super.key,
    this.initialProfile = const PlayerProfile(),
    this.profileStore,
    this.storageUnavailable = false,
  });

  final PlayerProfile initialProfile;
  final ProfileStore? profileStore;
  final bool storageUnavailable;

  @override
  State<SharifRushApp> createState() => _SharifRushAppState();
}

class _SharifRushAppState extends State<SharifRushApp>
    with WidgetsBindingObserver {
  late final GameFlowController _flow;

  @override
  void initState() {
    super.initState();
    _flow = GameFlowController(
      profile: widget.initialProfile,
      persistProfile: widget.profileStore?.save,
      storageUnavailable: widget.storageUnavailable,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _flow.pause();
    }
    // Returning to the foreground deliberately does not resume a run.
  }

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
    WidgetsBinding.instance.removeObserver(this);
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
            builder: (context, _) => PopScope<Object?>(
              canPop: _flow.status == GameStatus.menu,
              onPopInvokedWithResult: (didPop, result) {
                if (!didPop) _flow.handleBack();
              },
              child: _buildScreen(),
            ),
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
      header: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 1.8,
          child: Image.asset(
            'assets/images/campus/menu_campus.png',
            fit: BoxFit.cover,
            cacheWidth: 768,
          ),
        ),
      ),
      children: [
        const Text(
          'Sharif University of Technology • Tehran',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFBCD8CD), fontSize: 12),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _menuStat(
                Icons.emoji_events,
                'Best score: ${_flow.profile.bestScore}',
                const Color(0xFFF9E5A0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _menuStat(
                Icons.toll,
                'Total coins: ${_flow.profile.totalCoins}',
                const Color(0xFFF6D55D),
              ),
            ),
          ],
        ),
        if (_flow.saveFailed) _storageWarning(),
        ElevatedButton(
          onPressed: _flow.start,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF6D55D),
            foregroundColor: const Color(0xFF202C34),
            minimumSize: const Size.fromHeight(48),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          child: const Text('Play'),
        ),
        const Text(
          'Swipe left or right to dodge obstacles, collect items and grab shields.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _menuStat(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x55203034),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _storageWarning() {
    return const Text(
      'Local save unavailable. Progress may not survive closing the app.',
      textAlign: TextAlign.center,
      style: TextStyle(color: Color(0xFFFFB4AB)),
    );
  }

  Widget _pauseMenu() {
    return GameMenuPanel(
      key: const ValueKey('pause'),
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
      key: const ValueKey('game-over'),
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
        if (_flow.saveFailed) _storageWarning(),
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
