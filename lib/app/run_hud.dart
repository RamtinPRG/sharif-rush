import 'package:material_ui/material_ui.dart';

import '../game/core/run_session.dart';

/// Temporary feedback for the gameplay prototype.
class RunHud extends StatelessWidget {
  const RunHud({super.key, required this.session, required this.child});

  final RunSession session;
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
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xE6202C34),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Lives: ${session.lives}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Coins: ${session.coins}',
                          style: const TextStyle(
                            color: Color(0xFFF6D55D),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (session.isGameOver)
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xF2202C34),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Game over',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
