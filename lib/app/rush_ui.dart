import 'package:material_ui/material_ui.dart';

/// One small palette for the title screen, scoreboard and run overlays.
abstract final class RushUi {
  static const ink = Color(0xFF182B26);
  static const panel = Color(0xFF223A32);
  static const paper = Color(0xFFF9EBD2);
  static const muted = Color(0xFFABC0B0);
  static const gold = Color(0xFFF2C360);
  static const line = Color(0xFF496258);
  static const danger = Color(0xFFFF8B7B);

  static ThemeData theme() {
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    );
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: gold,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: ink,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: ink,
          elevation: 0,
          minimumSize: const Size.fromHeight(54),
          shape: shape,
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: paper,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: line),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: muted,
          minimumSize: const Size.fromHeight(48),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Numbers get the visual emphasis; labels remain accessible and visible.
/// Scale long counters down to their allotted width instead of overflowing.
class RushMetric extends StatelessWidget {
  const RushMetric({
    super.key,
    required this.label,
    required this.value,
    required this.valueKey,
    this.color = RushUi.paper,
    this.size = 28,
    this.labelSize = 12,
  });

  final String label;
  final int value;
  final Key valueKey;
  final Color color;
  final double size;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: RushUi.muted,
              fontSize: labelSize,
              fontWeight: FontWeight.w600,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '$value',
              key: valueKey,
              style: TextStyle(
                color: color,
                fontSize: size,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                height: 1.05,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
