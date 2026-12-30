import 'package:material_ui/material_ui.dart';

/// Shared layout for main menu, pause and game-over screens.
class GameMenuPanel extends StatelessWidget {
  const GameMenuPanel({
    super.key,
    required this.title,
    required this.children,
    this.overlay = false,
    this.header,
  });

  final String title;
  final List<Widget> children;
  final bool overlay;
  final Widget? header;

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
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF365157), Color(0xFF22333D)],
                ),
                border: Border.all(color: const Color(0x5572C2B0)),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (header != null) ...[
                      header!,
                      const SizedBox(height: 12),
                    ],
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
