import 'package:material_ui/material_ui.dart';

import 'app/sharif_rush_app.dart';
import 'services/profile_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final store = await ProfileStore.open();
    runApp(SharifRushApp(initialProfile: store.load(), profileStore: store));
  } catch (error) {
    debugPrint('Could not load player profile: $error');
    // Keep the game playable even when the storage plugin is unavailable.
    runApp(const SharifRushApp(storageUnavailable: true));
  }
}
