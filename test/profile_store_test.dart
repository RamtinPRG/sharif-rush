import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/game/core/player_profile.dart';
import 'package:sharif_rush/services/profile_store.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Missing profile starts at zero', () async {
    final store = await ProfileStore.open();
    expect(store.load().bestScore, 0);
    expect(store.load().totalCoins, 0);
  });

  test('Profile survives saving, reloading and opening a new store', () async {
    final preferences = await SharedPreferences.getInstance();
    final store = ProfileStore(preferences);
    await store.save(const PlayerProfile(bestScore: 1200, totalCoins: 75));
    await preferences.reload();

    final reopened = await ProfileStore.open();
    expect(reopened.load().bestScore, 1200);
    expect(reopened.load().totalCoins, 75);
  });

  test('Rapid saves keep the latest complete profile', () async {
    final store = await ProfileStore.open();
    await Future.wait([
      store.save(const PlayerProfile(bestScore: 100, totalCoins: 5)),
      store.save(const PlayerProfile(bestScore: 200, totalCoins: 25)),
    ]);

    expect(store.load().bestScore, 200);
    expect(store.load().totalCoins, 25);
  });

  test('Invalid or negative profile fields are handled safely', () async {
    SharedPreferences.setMockInitialValues({
      ProfileStore.storageKey: '{"bestScore":-7,"totalCoins":"invalid"}',
    });
    final store = await ProfileStore.open();
    expect(store.load().bestScore, 0);
    expect(store.load().totalCoins, 0);
  });

  test('Malformed profile JSON does not prevent app startup', () async {
    SharedPreferences.setMockInitialValues({
      ProfileStore.storageKey: 'not JSON',
    });
    final store = await ProfileStore.open();
    expect(store.load().bestScore, 0);
    expect(store.load().totalCoins, 0);
  });
}
