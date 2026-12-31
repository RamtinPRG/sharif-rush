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
              top: 10,
              left: 10,
              right: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xF2223933),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x99E3C895)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55382614),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 5, 4, 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _stat(
                              Icons.emoji_events,
                              'Score: ${session.score}',
                              Colors.white,
                            ),
                            _stat(
                              Icons.toll,
                              'Coins: ${session.coins}',
                              const Color(0xFFF6D55D),
                            ),
                            _lives(),
                            if (session.hasShield)
                              _stat(
                                Icons.shield,
                                'Shield ready',
                                const Color(0xFF8AFFF0),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Pause',
                        color: const Color(0xFFFFE9B5),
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

  Widget _lives() {
    return _chip(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < RunSession.initialLives; i++)
            Icon(
              i < session.lives ? Icons.favorite : Icons.favorite_border,
              color: i < session.lives
                  ? const Color(0xFFFF8179)
                  : const Color(0xFF849096),
              size: 15,
            ),
          const SizedBox(width: 4),
          Text(
            'Lives: ${session.lives}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x332D6553),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x335C8974)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: child,
      ),
    );
  }

  Widget _stat(IconData icon, String value, Color color) {
    return _chip(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              value,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
