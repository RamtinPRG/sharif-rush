import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sharif_rush/app/run_hud.dart';
import 'package:sharif_rush/game/core/run_session.dart';

void main() {
  testWidgets('Narrow HUD reports health, coins and shield correctly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(260, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final session = RunSession();
    addTearDown(session.dispose);
    var paused = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RunHud(
            session: session,
            onPause: () => paused = true,
            child: const ColoredBox(color: Colors.black),
          ),
        ),
      ),
    );
    expect(find.text('Lives: 3'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(find.text('Coins: 0'), findsOneWidget);

    session.tryHit();
    session.collect(20);
    session.activateShield();
    await tester.pump();

    expect(find.text('Lives: 2'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text('Coins: 20'), findsOneWidget);
    expect(find.text('Shield ready'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Pause'));
    expect(paused, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
