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
    final panel = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2C4E4C), Color(0xFF17272E)],
          ),
          border: Border.all(color: const Color(0x8872C2B0)),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) ...[header!, const SizedBox(height: 14)],
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFFFF3D1),
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 16),
              for (final child in children) ...[
                child,
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: overlay ? const Color(0xD916242B) : null,
        gradient: overlay
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF31574F), Color(0xFF14232D)],
              ),
      ),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          // Animate the panel alone. Never replace or animate the game
          // widget itself on pause/resume; its engine stays frozen.
          child: overlay
              ? TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: panel,
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 10),
                      child: child,
                    ),
                  ),
                )
              : panel,
        ),
      ),
    );
  }
}
