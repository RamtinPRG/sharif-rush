import 'dart:math' as math;

/// State that survives individual runs. Disk storage is added separately.
class PlayerProfile {
  const PlayerProfile({this.bestScore = 0, this.totalCoins = 0});

  final int bestScore;
  final int totalCoins;

  PlayerProfile withCompletedRun({required int score, required int coins}) {
    return PlayerProfile(
      bestScore: math.max(bestScore, score),
      totalCoins: totalCoins + coins,
    );
  }
}
