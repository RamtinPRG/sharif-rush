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
    expect(_status('Lives: 3'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(_metric(tester, 'hud-coins'), '0');

    session.tryHit();
    session.collect(20);
    session.activateShield();
    await tester.pump();

    expect(_status('Lives: 2'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(_metric(tester, 'hud-coins'), '20');
    expect(_status('Shield ready'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(tester.takeException(), isNull);

    session.advance(2, distanceDelta: 1234567);
    session.collect(123456789);
    await tester.pump();
    expect(_metric(tester, 'hud-score'), '123456700');
    expect(_metric(tester, 'hud-coins'), '123456809');
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Pause'));
    expect(paused, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Finder _status(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

String? _metric(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(ValueKey(key))).data;
}
