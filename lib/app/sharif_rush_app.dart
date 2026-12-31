import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/core/game_status.dart';
import '../game/core/player_profile.dart';
import '../game/sharif_rush_game.dart';
import '../services/profile_store.dart';
import 'campus_title_art.dart';
import 'game_flow_controller.dart';
import 'game_menu_panel.dart';
import 'run_hud.dart';
import 'rush_ui.dart';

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
      theme: RushUi.theme(),
      home: Scaffold(
        backgroundColor: RushUi.ink,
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final artHeight = (constraints.maxHeight * 0.36)
            .clamp(140.0, 320.0)
            .toDouble();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 22, 24, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: 'SHARIF '),
                                  TextSpan(
                                    text: 'RUSH',
                                    style: TextStyle(color: RushUi.gold),
                                  ),
                                ],
                              ),
                              style: TextStyle(
                                color: RushUi.paper,
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -2,
                                height: 1,
                              ),
                              semanticsLabel: 'Sharif Rush',
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Sharif University of Technology, Tehran',
                            style: TextStyle(
                              color: RushUi.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CampusTitleArt(height: artHeight),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _records(
                            RushMetric(
                              label: 'Best score',
                              value: _flow.profile.bestScore,
                              valueKey: const ValueKey('menu-best-score'),
                              size: 32,
                            ),
                            RushMetric(
                              label: 'Total coins',
                              value: _flow.profile.totalCoins,
                              valueKey: const ValueKey('menu-total-coins'),
                              color: RushUi.gold,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_flow.saveFailed) ...[
                            _storageWarning(),
                            const SizedBox(height: 12),
                          ],
                          ElevatedButton(
                            onPressed: _flow.start,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow, size: 24),
                                SizedBox(width: 6),
                                Text('Play'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Swipe left or right to dodge obstacles and collect items.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: RushUi.muted,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _records(Widget first, Widget second) {
    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(
          height: 44,
          child: VerticalDivider(width: 1, thickness: 1, color: RushUi.line),
        ),
        const SizedBox(width: 20),
        Expanded(child: second),
      ],
    );
  }

  Widget _storageWarning() {
    return const Text(
      'Local save unavailable. Progress may not survive closing the app.',
      style: TextStyle(color: RushUi.danger, fontSize: 13),
    );
  }

  Widget _pauseMenu() {
    return GameMenuPanel(
      key: const ValueKey('pause'),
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
      title: 'Game over',
      children: [
        RushMetric(
          label: 'Final score',
          value: game.session.score,
          valueKey: const ValueKey('result-score'),
          size: 48,
        ),
        const Divider(color: RushUi.line, height: 1),
        _records(
          RushMetric(
            label: 'Best score',
            value: _flow.profile.bestScore,
            valueKey: const ValueKey('result-best-score'),
          ),
          RushMetric(
            label: 'Coins earned',
            value: game.session.coins,
            valueKey: const ValueKey('result-coins'),
            color: RushUi.gold,
          ),
        ),
        if (_flow.saveFailed) _storageWarning(),
        const SizedBox(height: 4),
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
