import 'package:material_ui/material_ui.dart';

import '../game/core/run_session.dart';
import 'rush_ui.dart';

/// A fixed-height scoreboard; no floating chips or wrapping counters.
/// Only the HUD rebuilds when visible session values change.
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
              top: 0,
              left: 0,
              right: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: RushUi.ink,
                  border: Border(
                    bottom: BorderSide(color: RushUi.gold, width: 2),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 9),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: RushMetric(
                          label: 'Score',
                          value: session.score,
                          valueKey: const ValueKey('hud-score'),
                          size: 25,
                          labelSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: RushMetric(
                          label: 'Coins',
                          value: session.coins,
                          valueKey: const ValueKey('hud-coins'),
                          color: RushUi.gold,
                          size: 23,
                          labelSize: 11,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _health(),
                      const SizedBox(width: 8),
                      const SizedBox(
                        height: 34,
                        child: VerticalDivider(
                          width: 1,
                          thickness: 1,
                          color: RushUi.line,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Pause',
                        color: RushUi.paper,
                        onPressed: onPause,
                        icon: const Icon(Icons.pause, size: 24),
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

  Widget _health() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Semantics(
          label: 'Lives: ${session.lives}',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < RunSession.initialLives; i++)
                Icon(
                  i < session.lives ? Icons.favorite : Icons.favorite_border,
                  color: i < session.lives ? RushUi.danger : RushUi.muted,
                  size: 17,
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: session.hasShield ? 'Shield ready' : 'No shield',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                session.hasShield ? Icons.shield : Icons.shield_outlined,
                size: 13,
                color: session.hasShield ? RushUi.gold : RushUi.muted,
              ),
              const SizedBox(width: 3),
              Text(
                session.hasShield ? 'Ready' : 'Shield',
                style: TextStyle(
                  color: session.hasShield ? RushUi.gold : RushUi.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
