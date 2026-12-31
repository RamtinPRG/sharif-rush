import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sharif_rush/app/sharif_rush_app.dart';
import 'package:sharif_rush/game/core/player_profile.dart';
import 'package:sharif_rush/game/core/runner_character.dart';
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

  testWidgets(
    'Control guide is accessible without cluttering the title screen',
    (tester) async {
      await tester.pumpWidget(const SharifRushApp());
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.text('Swipe left or right to dodge obstacles and collect items.'),
        findsNothing,
      );

      await tester.tap(find.byTooltip('How to play'));
      await tester.pumpAndSettle();
      expect(find.text('How to play'), findsOneWidget);
      expect(
        find.textContaining('Swipe left or right to switch lanes'),
        findsOneWidget,
      );
      expect(find.textContaining('Swipe up to jump'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('How to play'), findsNothing);
      expect(find.text('Play'), findsOneWidget);
      expect(find.byType(GameWidget<SharifRushGame>), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Main menu starts, pauses and resumes a run', (tester) async {
    await tester.pumpWidget(const SharifRushApp());

    expect(find.text('Play'), findsOneWidget);
    expect(_metric(tester, 'menu-best-score'), '0');
    expect(find.byType(GameWidget<SharifRushGame>), findsNothing);

    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(GameWidget<SharifRushGame>), findsOneWidget);
    final game = tester
        .widget<GameWidget<SharifRushGame>>(
          find.byType(GameWidget<SharifRushGame>),
        )
        .game;
    await tester.pump(const Duration(milliseconds: 230));
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(_metric(tester, 'hud-coins'), '0');

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    // The overlay animates without advancing the paused game.
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Paused'), findsNothing);
    expect(
      tester
          .widget<GameWidget<SharifRushGame>>(
            find.byType(GameWidget<SharifRushGame>),
          )
          .game,
      same(game),
    );

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Upward swipes jump and sideways swipes still change lanes', (
    tester,
  ) async {
    await tester.pumpWidget(const SharifRushApp());
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 230));

    final finder = find.byType(GameWidget<SharifRushGame>);
    final game = tester.widget<GameWidget<SharifRushGame>>(finder).game!;
    final center = tester.getCenter(finder);

    Future<void> swipe(Offset direction) async {
      final gesture = await tester.startGesture(center);
      await gesture.moveBy(direction * 40);
      await gesture.moveBy(direction * 80);
      await gesture.up();
      await tester.pump();
    }

    await swipe(const Offset(0, -1));
    expect(game.jump.isJumping, isTrue);
    expect(game.movement.targetLane, 1);

    await swipe(const Offset(1, 0));
    expect(game.movement.targetLane, 2);
    await swipe(const Offset(0, 1));
    expect(game.movement.targetLane, 2);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Store purchases equip a character and update the balance', (
    tester,
  ) async {
    await tester.pumpWidget(
      const SharifRushApp(initialProfile: PlayerProfile(totalCoins: 200)),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Store'));
    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();
    expect(find.text('Characters'), findsOneWidget);
    expect(_metric(tester, 'store-balance'), '200');
    expect(find.text('Selected'), findsOneWidget);

    final buyAthlete = find.byKey(const ValueKey('buy-athlete'));
    await tester.ensureVisible(buyAthlete);
    await tester.tap(buyAthlete);
    await tester.pumpAndSettle();
    expect(_metric(tester, 'store-balance'), '50');
    expect(buyAthlete, findsNothing);
    final scholar = tester.widget<ElevatedButton>(
      find.byKey(const ValueKey('buy-scholar')),
    );
    expect(scholar.onPressed, isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_metric(tester, 'menu-total-coins'), '50');
    await tester.ensureVisible(find.text('Play'));
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump();
    final game = tester
        .widget<GameWidget<SharifRushGame>>(
          find.byType(GameWidget<SharifRushGame>),
        )
        .game!;
    expect(game.character, RunnerCharacter.athlete);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Store fits a narrow portrait viewport and scrolls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(260, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const SharifRushApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Store'));
    await tester.tap(find.text('Store'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Explorer'),
      180,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Explorer'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Loaded profile is visible on the main menu', (tester) async {
    await tester.pumpWidget(
      const SharifRushApp(
        initialProfile: PlayerProfile(bestScore: 250, totalCoins: 90),
      ),
    );
    expect(_metric(tester, 'menu-best-score'), '250');
    expect(_metric(tester, 'menu-total-coins'), '90');
  });

  testWidgets('Game over presents score and earned coins, then restarts', (
    tester,
  ) async {
    await tester.pumpWidget(const SharifRushApp());
    await tester.tap(find.text('Play'));
    await tester.pump();
    await tester.pump();
    final game = tester
        .widget<GameWidget<SharifRushGame>>(
          find.byType(GameWidget<SharifRushGame>),
        )
        .game!;
    game.session.advance(0, distanceDelta: 1.5);
    game.session.collect(20);
    for (var i = 0; i < 3; i++) {
      game.session.advance(2);
      game.session.tryHit();
    }
    final finalScore = game.session.score.toString();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Game over'), findsOneWidget);
    expect(_metric(tester, 'result-score'), finalScore);
    expect(_metric(tester, 'result-best-score'), finalScore);
    expect(_metric(tester, 'result-coins'), '20');

    await tester.tap(find.text('Play again'));
    await tester.pump();
    expect(find.text('Game over'), findsNothing);
    expect(_metric(tester, 'hud-coins'), '0');
    expect(find.byIcon(Icons.favorite), findsNWidgets(3));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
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

String? _metric(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(ValueKey(key))).data;
}
