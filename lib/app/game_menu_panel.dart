import 'package:material_ui/material_ui.dart';

/// Shared layout for main menu, pause and game-over screens.
class GameMenuPanel extends StatelessWidget {
  const GameMenuPanel({
    super.key,
    required this.title,
    required this.children,
    this.overlay = false,
  });

  final String title;
  final List<Widget> children;
  final bool overlay;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: overlay ? const Color(0xD916242B) : const Color(0xFF202C34),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF293B43),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    for (final child in children) ...[
                      child,
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
