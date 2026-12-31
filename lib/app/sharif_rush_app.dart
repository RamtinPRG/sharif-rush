import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/core/game_status.dart';
import '../game/core/player_profile.dart';
import '../game/sharif_rush_game.dart';
import '../services/game_audio.dart';
import '../services/music_director.dart';
import '../services/profile_store.dart';
import 'campus_title_art.dart';
import 'character_store.dart';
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
  final MusicDirector _musicDirector = MusicDirector();
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    _flow = GameFlowController(
      profile: widget.initialProfile,
      persistProfile: widget.profileStore?.save,
      storageUnavailable: widget.storageUnavailable,
    );
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
    _flow.addListener(_syncMusic);
    _syncMusic();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _flow.pause();
    _syncMusic();
    // Returning to the foreground deliberately does not resume a run.
  }

  void _syncMusic() {
    final command = _musicDirector.update(
      status: _flow.status,
      foreground: _foreground,
      run: _flow.game,
    );
    if (command != null) unawaited(GameAudio.music(command));
  }

  // Consume each swipe at most once, using its dominant axis.
  static const double _swipeThreshold = 24;
  Offset _dragDistance = Offset.zero;
  bool _swipeConsumed = false;

  void _onDragStart(DragStartDetails details) {
    _dragDistance = Offset.zero;
    _swipeConsumed = false;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_flow.status != GameStatus.playing || _swipeConsumed) return;
    _dragDistance += details.delta;
    final dx = _dragDistance.dx;
    final dy = _dragDistance.dy;
    if (dx.abs() < _swipeThreshold && dy.abs() < _swipeThreshold) return;

    _swipeConsumed = true;
    if (dy.abs() > dx.abs()) {
      if (dy < 0) _flow.game?.jumpUp();
      // Downward swipes deliberately do nothing.
    } else if (dx < 0) {
      _flow.game?.moveLeft();
    } else {
      _flow.game?.moveRight();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flow.removeListener(_syncMusic);
    unawaited(GameAudio.music(MusicCommand.stop));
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
              child: _buildScreen(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final status = _flow.status;
    if (status == GameStatus.menu) {
      return _enterScreen(
        context,
        const ValueKey('main-menu'),
        _mainMenu(),
        slide: true,
      );
    }

    final game = _flow.game!;
    return _enterScreen(
      context,
      ObjectKey(game),
      Stack(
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
              onPanStart: _onDragStart,
              onPanUpdate: _onDragUpdate,
              child: GameWidget<SharifRushGame>(game: game),
            ),
          ),
          if (status == GameStatus.paused) _pauseMenu(),
          if (status == GameStatus.gameOver) _gameOverMenu(game),
        ],
      ),
    );
  }

  /// Animate only the incoming screen. An outgoing game is removed immediately
  /// instead of keeping a disposed game/session alive during a crossfade.
  /// The key stays the same when pausing or resuming the same run.
  Widget _enterScreen(
    BuildContext context,
    Key key,
    Widget child, {
    bool slide = false,
  }) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      key: key,
      tween: Tween(begin: 0.0, end: 1.0),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: slide
            ? Transform.translate(
                offset: Offset(0, (1 - value) * 8),
                child: child,
              )
            : child,
      ),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const FittedBox(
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
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Sharif University of Technology, Tehran',
                                  style: TextStyle(
                                    color: RushUi.muted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'How to play',
                                color: RushUi.muted,
                                onPressed: () => _showGuide(context),
                                icon: const Icon(Icons.help_outline, size: 22),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    CampusTitleArt(
                      height: artHeight,
                      character: _flow.profile.selectedCharacter,
                    ),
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
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => CharacterStore(flow: _flow),
                              ),
                            ),
                            child: const Text('Store'),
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

  void _showGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: RushUi.ink,
        title: const Text('How to play'),
        content: const Text(
          'Swipe left or right to switch lanes. Swipe up to jump over '
          'obstacles. Time your jumps, collect '
          'items for coins, and pick up a shield to block one hit. '
          'You have three lives.',
          style: TextStyle(color: RushUi.paper, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: TextButton.styleFrom(minimumSize: const Size(88, 48)),
            child: const Text('Got it'),
          ),
        ],
      ),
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
