import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/common/perf.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';

void main() {
  group('Perf', () {
    test('nameMap contains all values', () {
      for (final perf in Perf.values) {
        expect(Perf.nameMap[perf.name], perf);
      }
    });

    test('fromVariantAndSpeed maps standard variant speeds', () {
      expect(Perf.fromVariantAndSpeed(Variant.standard, Speed.ultraBullet), Perf.ultraBullet);
      expect(Perf.fromVariantAndSpeed(Variant.standard, Speed.bullet), Perf.bullet);
      expect(Perf.fromVariantAndSpeed(Variant.standard, Speed.blitz), Perf.blitz);
      expect(Perf.fromVariantAndSpeed(Variant.standard, Speed.rapid), Perf.rapid);
      expect(Perf.fromVariantAndSpeed(Variant.standard, Speed.classical), Perf.classical);
      expect(Perf.fromVariantAndSpeed(Variant.standard, Speed.correspondence), Perf.correspondence);
    });

    test('fromVariantAndSpeed maps non-standard variants regardless of speed', () {
      expect(Perf.fromVariantAndSpeed(Variant.chess960, Speed.blitz), Perf.chess960);
      expect(Perf.fromVariantAndSpeed(Variant.antichess, Speed.bullet), Perf.antichess);
      expect(Perf.fromVariantAndSpeed(Variant.kingOfTheHill, Speed.rapid), Perf.kingOfTheHill);
      expect(Perf.fromVariantAndSpeed(Variant.threeCheck, Speed.blitz), Perf.threeCheck);
      expect(Perf.fromVariantAndSpeed(Variant.atomic, Speed.bullet), Perf.atomic);
      expect(Perf.fromVariantAndSpeed(Variant.horde, Speed.rapid), Perf.horde);
      expect(Perf.fromVariantAndSpeed(Variant.racingKings, Speed.blitz), Perf.racingKings);
      expect(Perf.fromVariantAndSpeed(Variant.crazyhouse, Speed.bullet), Perf.crazyhouse);
      expect(Perf.fromVariantAndSpeed(Variant.fromPosition, Speed.blitz), Perf.fromPosition);
    });
  });

  group('PerfExtension on Pick', () {
    test('asPerfOrThrow parses by name', () {
      expect(Pick('bullet').asPerfOrThrow(), Perf.bullet);
      expect(Pick('blitz').asPerfOrThrow(), Perf.blitz);
      expect(Pick('rapid').asPerfOrThrow(), Perf.rapid);
      expect(Pick('classical').asPerfOrThrow(), Perf.classical);
      expect(Pick('puzzle').asPerfOrThrow(), Perf.puzzle);
    });

    test('asPerfOrThrow parses by title (case-insensitive)', () {
      expect(Pick('Bullet').asPerfOrThrow(), Perf.bullet);
      expect(Pick('UltraBullet').asPerfOrThrow(), Perf.ultraBullet);
      expect(Pick('King of the Hill').asPerfOrThrow(), Perf.kingOfTheHill);
      expect(Pick('Three-check').asPerfOrThrow(), Perf.threeCheck);
      expect(Pick('Racing Kings').asPerfOrThrow(), Perf.racingKings);
    });

    test('asPerfOrThrow handles "puzzles" alias', () {
      expect(Pick('Puzzles').asPerfOrThrow(), Perf.puzzle);
    });

    test('asPerfOrThrow parses map with key field', () {
      expect(Pick({'key': 'bullet'}).asPerfOrThrow(), Perf.bullet);
      expect(Pick({'key': 'blitz'}).asPerfOrThrow(), Perf.blitz);
    });

    test('asPerfOrThrow returns Perf when value is already Perf', () {
      expect(Pick(Perf.rapid).asPerfOrThrow(), Perf.rapid);
    });

    test('asPerfOrThrow throws for invalid string', () {
      expect(() => Pick('notaperf').asPerfOrThrow(), throwsA(isA<PickException>()));
    });

    test('asPerfOrThrow throws for int', () {
      expect(() => Pick(42).asPerfOrThrow(), throwsA(isA<PickException>()));
    });

    test('asPerfOrNull returns null for null', () {
      expect(Pick(null).asPerfOrNull(), isNull);
    });

    test('asPerfOrNull returns null for invalid string', () {
      expect(Pick('invalid').asPerfOrNull(), isNull);
    });

    test('asPerfOrNull returns perf for valid string', () {
      expect(Pick('blitz').asPerfOrNull(), Perf.blitz);
    });
  });
}
