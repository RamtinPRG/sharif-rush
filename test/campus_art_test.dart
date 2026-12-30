import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/art/campus_art.dart';
import 'package:sharif_rush/game/core/item_types.dart';

void main() {
  test('Every sprite is present as a PNG file', () {
    for (final name in CampusArt.names) {
      final file = File('assets/images/campus/$name.png');
      expect(file.existsSync(), isTrue, reason: name);
      expect(
        file.readAsBytesSync().take(8),
        orderedEquals([137, 80, 78, 71, 13, 10, 26, 10]),
        reason: name,
      );
    }
    expect(CampusArt.names.toSet(), hasLength(16));
  });

  test('Every obstacle and collectible has a matching asset', () {
    for (final type in ObstacleType.values) {
      expect(CampusArt.names, contains(type.name));
    }
    for (final type in CollectibleType.values) {
      final name = type == CollectibleType.studentCard
          ? 'student_card'
          : type.name;
      expect(CampusArt.names, contains(name));
    }
  });
}
