import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:sharif_rush/game/art/campus_art.dart';
import 'package:sharif_rush/game/core/item_types.dart';
import 'package:sharif_rush/game/core/runner_character.dart';

void main() {
  test(
    'Jump rendering scales and raises artwork without changing its base',
    () {
      const ground = Rect.fromLTWH(10, 20, 40, 48);
      expect(raisedRunnerBox(ground, 0), ground);
      final apex = raisedRunnerBox(ground, 1);
      expect(apex.width, closeTo(ground.width * 1.34, 1e-8));
      expect(apex.height, closeTo(ground.height * 1.34, 1e-8));
      expect(apex.center.dx, closeTo(ground.center.dx, 1e-8));
      expect(apex.center.dy, lessThan(ground.center.dy));
    },
  );

  test('Every sprite is present as a PNG file', () {
    final assets = [
      ...CampusArt.names,
      CampusArt.legacyRunAtlasName,
      CampusArt.runAtlasName,
      RunnerArtLayout.outfitAtlasName,
      CampusArt.itemAtlasName,
      CampusArt.groundAssetName,
      CampusArt.menuAssetName,
    ];
    for (final name in assets) {
      final file = File('assets/images/campus/$name.png');
      expect(file.existsSync(), isTrue, reason: name);
      expect(
        file.readAsBytesSync().take(8),
        orderedEquals([137, 80, 78, 71, 13, 10, 26, 10]),
        reason: name,
      );
    }
    expect(assets.toSet(), hasLength(22));
  });

  test('Every new character has four non-overlapping in-bounds frames', () {
    final bytes = File(
      'assets/images/campus/${RunnerArtLayout.outfitAtlasName}.png',
    ).readAsBytesSync();
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(16), 1024);
    expect(header.getUint32(20), 1536);
    final rects = [
      for (final character in RunnerCharacter.values.skip(1))
        ...RunnerArtLayout.frameRects(character),
    ];
    expect(rects, hasLength(16));
    for (var i = 0; i < rects.length; i++) {
      final rect = rects[i];
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(1024));
      expect(rect.bottom, lessThanOrEqualTo(1536));
      for (var j = 0; j < i; j++) {
        expect(rect.overlaps(rects[j]), isFalse);
      }
    }
  });

  test('Running atlas has the documented dimensions and eight cells', () {
    final bytes = File('assets/images/campus/${CampusArt.runAtlasName}.png')
        .readAsBytesSync();
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(16), RunCycle.atlasWidth);
    expect(header.getUint32(20), RunCycle.atlasHeight);

    final frames = [
      ...RunCycle.frameRects(chaser: false),
      ...RunCycle.frameRects(chaser: true),
    ];
    expect(frames, hasLength(8));
    for (var i = 0; i < frames.length; i++) {
      final frame = frames[i];
      expect(frame.left, greaterThanOrEqualTo(0));
      expect(frame.top, greaterThanOrEqualTo(0));
      expect(frame.right, lessThanOrEqualTo(RunCycle.atlasWidth));
      expect(frame.bottom, lessThanOrEqualTo(RunCycle.atlasHeight));
      expect(frame.size, const Size(340, 480));
      for (var j = 0; j < i; j++) {
        expect(frame.overlaps(frames[j]), isFalse);
      }
    }
  });

  test(
    'Animation advances through all frames and wraps in simulation time',
    () {
      for (var i = 0; i < RunCycle.frameCount * 3; i++) {
        final sampleTime = (i + 0.5) * RunCycle.frameDuration;
        expect(RunCycle.frameIndex(sampleTime), i % RunCycle.frameCount);
      }
      expect(RunCycle.frameIndex(0), 0);
    },
  );

  test(
    'Overhead item atlas contains nine non-overlapping in-bounds sprites',
    () {
      final bytes = File('assets/images/campus/${CampusArt.itemAtlasName}.png')
          .readAsBytesSync();
      final header = ByteData.sublistView(bytes);
      expect(header.getUint32(16), ItemAtlas.size);
      expect(header.getUint32(20), ItemAtlas.size);

      final rects = ItemAtlas.rects.values.toList();
      expect(rects, hasLength(9));
      for (var i = 0; i < rects.length; i++) {
        final rect = rects[i];
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.top, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(ItemAtlas.size));
        expect(rect.bottom, lessThanOrEqualTo(ItemAtlas.size));
        for (var j = 0; j < i; j++) {
          expect(rect.overlaps(rects[j]), isFalse);
        }
      }
    },
  );

  test('Ground strip matches its documented source geometry', () {
    final bytes = File('assets/images/campus/${CampusArt.groundAssetName}.png')
        .readAsBytesSync();
    final header = ByteData.sublistView(bytes);
    expect(header.getUint32(16), 1024);
    expect(header.getUint32(20), 1536);
  });

  test('Every obstacle and collectible has a matching asset', () {
    for (final type in ObstacleType.values) {
      expect(ItemAtlas.rects.keys, contains(type.name));
    }
    for (final type in CollectibleType.values) {
      final name = type == CollectibleType.studentCard
          ? 'student_card'
          : type.name;
      expect(ItemAtlas.rects.keys, contains(name));
    }
  });
}
