import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sharif_rush/app/sharif_rush_app.dart';
import 'package:sharif_rush/game/core/player_profile.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';

void main() {
  testWidgets('Main menu fits a narrow portrait viewport', (tester) async {
    tester.view.physicalSize = const Size(260, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SharifRushApp());
    await tester.pump();
    expect(find.text('Play'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Main menu starts, pauses and resumes a run', (tester) async {
    await tester.pumpWidget(const SharifRushApp());

    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Best score: 0'), findsOneWidget);
    expect(find.byType(GameWidget<SharifRushGame>), findsNothing);

    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(GameWidget<SharifRushGame>), findsOneWidget);
    expect(find.text('Lives: 3'), findsOneWidget);
    expect(find.text('Coins: 0'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    // The overlay animates without advancing the paused game.
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Paused'), findsNothing);

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Loaded profile is visible on the main menu', (tester) async {
    await tester.pumpWidget(
      const SharifRushApp(
        initialProfile: PlayerProfile(bestScore: 250, totalCoins: 90),
      ),
    );
    expect(find.text('Best score: 250'), findsOneWidget);
    expect(find.text('Total coins: 90'), findsOneWidget);
  });

  testWidgets('Background and foreground require explicit resume', (
    tester,
  ) async {
    await tester.pumpWidget(const SharifRushApp());
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Paused'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Android Back pauses instead of exiting gameplay', (
    tester,
  ) async {
    await tester.pumpWidget(const SharifRushApp());
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
