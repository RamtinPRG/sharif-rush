import 'package:material_ui/material_ui.dart';

import '../game/core/run_session.dart';

/// HUD updates only when the run's visible score, lives or coins change.
class RunHud extends StatelessWidget {
  const RunHud({
    super.key,
    required this.session,
    required this.onPause,
    required this.child,
  });

  final RunSession session;
  final VoidCallback? onPause;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      child: child,
      builder: (context, gameView) {
        return Stack(
          fit: StackFit.expand,
          children: [
            gameView!,
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xE6202C34),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x4472C2B0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            _stat('Score: ${session.score}', Colors.white),
                            _stat('Lives: ${session.lives}', Colors.white),
                            _stat(
                              'Coins: ${session.coins}',
                              const Color(0xFFF6D55D),
                            ),
                            if (session.hasShield)
                              _stat('Shield ready', const Color(0xFF8AFFF0)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Pause',
                        color: Colors.white,
                        onPressed: onPause,
                        icon: const Icon(Icons.pause),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _stat(String value, Color color) {
    return Text(
      value,
      style: TextStyle(color: color, fontWeight: FontWeight.bold),
    );
  }
}
