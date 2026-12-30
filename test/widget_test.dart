import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sharif_rush/app/sharif_rush_app.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';

void main() {
  testWidgets('App embeds the Sharif Rush game', (tester) async {
    await tester.pumpWidget(const SharifRushApp());
    await tester.pump();

    expect(find.byType(GameWidget<SharifRushGame>), findsOneWidget);
    expect(find.text('Score: 0'), findsOneWidget);
    expect(find.text('Lives: 3'), findsOneWidget);
    expect(find.text('Coins: 0'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Remove the game widget to stop its continuously running ticker.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
