import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sharif_rush/app/sharif_rush_app.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';

void main() {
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

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('Paused'), findsNothing);

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
