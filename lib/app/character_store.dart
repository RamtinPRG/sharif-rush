import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../game/art/campus_art.dart';
import '../game/core/player_profile.dart';
import '../game/core/runner_character.dart';
import 'game_flow_controller.dart';
import 'rush_ui.dart';

/// Opened as a normal Flutter route while the game stays in menu state.
/// The title music therefore continues and Android Back returns to the menu.
class CharacterStore extends StatelessWidget {
  const CharacterStore({super.key, required this.flow});

  final GameFlowController flow;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RushUi.ink,
      appBar: AppBar(
        backgroundColor: RushUi.ink,
        foregroundColor: RushUi.paper,
        title: const Text(
          'Characters',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: flow,
          builder: (context, _) {
            final profile = flow.profile;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Coin balance',
                              style: TextStyle(color: RushUi.muted),
                            ),
                          ),
                          const Icon(
                            Icons.monetization_on,
                            color: RushUi.gold,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${profile.totalCoins}',
                                key: const ValueKey('store-balance'),
                                style: const TextStyle(
                                  color: RushUi.gold,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (flow.saveFailed)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                        child: Text(
                          'Local save unavailable. Changes may not persist.',
                          style: TextStyle(color: RushUi.danger, fontSize: 13),
                        ),
                      ),
                    const Divider(height: 1, color: RushUi.line),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: RunnerCharacter.values.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final character = RunnerCharacter.values[index];
                          return _CharacterTile(
                            character: character,
                            profile: profile,
                            onBuy: () => flow.purchaseCharacter(character),
                            onEquip: () => flow.equipCharacter(character),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CharacterTile extends StatelessWidget {
  const _CharacterTile({
    required this.character,
    required this.profile,
    required this.onBuy,
    required this.onEquip,
  });

  final RunnerCharacter character;
  final PlayerProfile profile;
  final VoidCallback onBuy;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final selected = profile.selectedCharacter == character;
    final owned = profile.owns(character);
    final canAfford = profile.totalCoins >= character.price;
    return DecoratedBox(
      key: ValueKey('character-${character.id}'),
      decoration: BoxDecoration(
        color: RushUi.panel,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? RushUi.gold : RushUi.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 68,
              height: 104,
              child: RunnerPortrait(character: character),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    character.label,
                    style: const TextStyle(
                      color: RushUi.paper,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    character.description,
                    style: const TextStyle(color: RushUi.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (selected)
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: RushUi.gold, size: 18),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Selected',
                            style: TextStyle(
                              color: RushUi.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  else if (owned)
                    OutlinedButton(
                      key: ValueKey('equip-${character.id}'),
                      onPressed: onEquip,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Equip'),
                    )
                  else
                    ElevatedButton(
                      key: ValueKey('buy-${character.id}'),
                      onPressed: canAfford ? onBuy : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              canAfford ? Icons.monetization_on : Icons.lock,
                              size: 17,
                            ),
                            const SizedBox(width: 5),
                            Text('Buy · ${character.price}'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Use the exact same source crop as the running sprite, not a separate
/// portrait that might disagree with the character selected in the store.
class RunnerPortrait extends StatelessWidget {
  const RunnerPortrait({super.key, required this.character});

  final RunnerCharacter character;

  @override
  Widget build(BuildContext context) {
    final crop = RunnerArtLayout.frameRects(character).first;
    final sheet = RunnerArtLayout.atlasSize(character);
    final name = RunnerArtLayout.atlasName(character);

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / crop.width,
          constraints.maxHeight / crop.height,
        );
        return Center(
          child: ClipRect(
            child: SizedBox(
              width: crop.width * scale,
              height: crop.height * scale,
              child: Stack(
                children: [
                  Positioned(
                    left: -crop.left * scale,
                    top: -crop.top * scale,
                    width: sheet.width * scale,
                    height: sheet.height * scale,
                    child: Image.asset(
                      'assets/images/campus/$name.png',
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
