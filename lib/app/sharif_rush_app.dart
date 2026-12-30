import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

import '../game/sharif_rush_game.dart';

class SharifRushApp extends StatefulWidget {
  const SharifRushApp({super.key});

  @override
  State<SharifRushApp> createState() => _SharifRushAppState();
}

class _SharifRushAppState extends State<SharifRushApp> {
  // Retain one game instance across Flutter rebuilds.
  final SharifRushGame _game = SharifRushGame();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sharif Rush',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF202C34),
        body: SafeArea(child: GameWidget<SharifRushGame>(game: _game)),
      ),
    );
  }
}
