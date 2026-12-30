import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/sharif_rush_game.dart';
import 'run_hud.dart';

class SharifRushApp extends StatefulWidget {
  const SharifRushApp({super.key});

  @override
  State<SharifRushApp> createState() => _SharifRushAppState();
}

class _SharifRushAppState extends State<SharifRushApp> {
  // Retain one game instance across Flutter rebuilds.
  final SharifRushGame _game = SharifRushGame();

  // Consume each horizontal gesture at most once.
  static const double _swipeThreshold = 24;
  double _dragDistance = 0;
  bool _swipeConsumed = false;

  void _onDragStart(DragStartDetails details) {
    _dragDistance = 0;
    _swipeConsumed = false;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_swipeConsumed) return;
    _dragDistance += details.delta.dx;
    if (_dragDistance.abs() < _swipeThreshold) return;

    _swipeConsumed = true;
    if (_dragDistance < 0) {
      _game.moveLeft();
    } else {
      _game.moveRight();
    }
  }

  @override
  void dispose() {
    _game.session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sharif Rush',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF202C34),
        body: SafeArea(
          child: RunHud(
            session: _game.session,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _onDragStart,
              onHorizontalDragUpdate: _onDragUpdate,
              child: GameWidget<SharifRushGame>(game: _game),
            ),
          ),
        ),
      ),
    );
  }
}
