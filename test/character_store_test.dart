import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/app/game_flow_controller.dart';
import 'package:sharif_rush/game/core/player_profile.dart';
import 'package:sharif_rush/game/core/runner_character.dart';

void main() {
  test('New profiles own and select only the free Student', () {
    const profile = PlayerProfile();
    expect(RunnerCharacter.values, hasLength(5));
    expect(profile.selectedCharacter, RunnerCharacter.student);
    expect(profile.unlockedCharacters, [RunnerCharacter.student]);
    expect(profile.purchaseCharacter(RunnerCharacter.student), isNull);
    expect(profile.purchaseCharacter(RunnerCharacter.athlete), isNull);
    expect(profile.equipCharacter(RunnerCharacter.athlete), isNull);
  });

  test('Purchase spends coins once and equips the owned character', () {
    const profile = PlayerProfile(bestScore: 200, totalCoins: 500);
    final purchased = profile.purchaseCharacter(RunnerCharacter.scholar)!;
    expect(profile.totalCoins, 500);
    expect(purchased.totalCoins, 150);
    expect(purchased.bestScore, 200);
    expect(purchased.owns(RunnerCharacter.student), isTrue);
    expect(purchased.owns(RunnerCharacter.scholar), isTrue);
    expect(purchased.selectedCharacter, RunnerCharacter.scholar);
    expect(purchased.purchaseCharacter(RunnerCharacter.scholar), isNull);
    expect(purchased.purchaseCharacter(RunnerCharacter.hacker), isNull);

    final equipped = purchased.equipCharacter(RunnerCharacter.student)!;
    expect(equipped.totalCoins, 150);
    expect(equipped.owns(RunnerCharacter.scholar), isTrue);
    expect(equipped.selectedCharacter, RunnerCharacter.student);
  });

  test('Banked runs preserve ownership and selection', () {
    final profile = const PlayerProfile(totalCoins: 150)
        .purchaseCharacter(RunnerCharacter.athlete)!;
    final updated = profile.withCompletedRun(score: 400, coins: 25);
    expect(updated.totalCoins, 25);
    expect(updated.bestScore, 400);
    expect(updated.selectedCharacter, RunnerCharacter.athlete);
    expect(updated.owns(RunnerCharacter.athlete), isTrue);
  });

  test(
    'Menu changes persist and the run uses the selected character',
    () async {
      final saved = <PlayerProfile>[];
      final flow = GameFlowController(
        profile: const PlayerProfile(totalCoins: 500),
        persistProfile: (profile) async {
          saved.add(profile);
        },
      );
      expect(flow.purchaseCharacter(RunnerCharacter.athlete), isTrue);
      expect(flow.purchaseCharacter(RunnerCharacter.athlete), isFalse);
      expect(flow.purchaseCharacter(RunnerCharacter.explorer), isFalse);
      expect(flow.equipCharacter(RunnerCharacter.scholar), isFalse);
      expect(flow.equipCharacter(RunnerCharacter.student), isTrue);
      expect(flow.equipCharacter(RunnerCharacter.athlete), isTrue);

      flow.start();
      expect(flow.game!.character, RunnerCharacter.athlete);
      expect(flow.equipCharacter(RunnerCharacter.student), isFalse);
      expect(flow.purchaseCharacter(RunnerCharacter.scholar), isFalse);
      flow.game!.session.collect(20);
      flow.pause();
      flow.returnToMenu();
      await Future<void>.delayed(Duration.zero);
      expect(flow.profile.totalCoins, 370);
      expect(flow.profile.selectedCharacter, RunnerCharacter.athlete);
      expect(saved, hasLength(4));
      expect(saved.last.owns(RunnerCharacter.athlete), isTrue);
      expect(saved.last.totalCoins, 370);
      flow.dispose();
    },
  );
}
