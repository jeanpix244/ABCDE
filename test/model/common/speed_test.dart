import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/speed.dart';
import 'package:lichess_mobile/src/model/common/time_increment.dart';

void main() {
  group('Speed.fromTimeIncrement', () {
    test('ultraBullet for very short games (1-29s)', () {
      expect(Speed.fromTimeIncrement(const TimeIncrement(15, 0)), Speed.ultraBullet);
      expect(Speed.fromTimeIncrement(const TimeIncrement(29, 0)), Speed.ultraBullet);
    });

    test('bullet for short games (30-179s)', () {
      expect(Speed.fromTimeIncrement(const TimeIncrement(30, 0)), Speed.bullet);
      expect(Speed.fromTimeIncrement(const TimeIncrement(60, 0)), Speed.bullet);
      expect(Speed.fromTimeIncrement(const TimeIncrement(120, 0)), Speed.bullet);
    });

    test('blitz for medium games (180-479s)', () {
      expect(Speed.fromTimeIncrement(const TimeIncrement(180, 0)), Speed.blitz);
      expect(Speed.fromTimeIncrement(const TimeIncrement(300, 0)), Speed.blitz);
    });

    test('rapid for longer games (480-1499s)', () {
      expect(Speed.fromTimeIncrement(const TimeIncrement(600, 0)), Speed.rapid);
      expect(Speed.fromTimeIncrement(const TimeIncrement(900, 0)), Speed.rapid);
    });

    test('classical for long games (1500-21599s)', () {
      expect(Speed.fromTimeIncrement(const TimeIncrement(1500, 0)), Speed.classical);
      expect(Speed.fromTimeIncrement(const TimeIncrement(1800, 0)), Speed.classical);
    });

    test('correspondence for very long games or zero time', () {
      expect(Speed.fromTimeIncrement(const TimeIncrement(0, 0)), Speed.correspondence);
    });

    test('increment affects estimated duration', () {
      // 60s + 2s*40 = 140s -> bullet
      expect(Speed.fromTimeIncrement(const TimeIncrement(60, 2)), Speed.bullet);
      // 60s + 5s*40 = 260s -> blitz
      expect(Speed.fromTimeIncrement(const TimeIncrement(60, 5)), Speed.blitz);
    });
  });

  group('Speed.nameMap', () {
    test('contains all speed values', () {
      for (final speed in Speed.values) {
        expect(Speed.nameMap[speed.name], speed);
      }
    });
  });

  group('SpeedExtension on Pick', () {
    test('asSpeedOrThrow returns Speed for valid string', () {
      expect(Pick('bullet').asSpeedOrThrow(), Speed.bullet);
      expect(Pick('blitz').asSpeedOrThrow(), Speed.blitz);
      expect(Pick('rapid').asSpeedOrThrow(), Speed.rapid);
      expect(Pick('classical').asSpeedOrThrow(), Speed.classical);
      expect(Pick('ultraBullet').asSpeedOrThrow(), Speed.ultraBullet);
      expect(Pick('correspondence').asSpeedOrThrow(), Speed.correspondence);
    });

    test('asSpeedOrThrow returns Speed when value is already a Speed', () {
      expect(Pick(Speed.bullet).asSpeedOrThrow(), Speed.bullet);
    });

    test('asSpeedOrThrow throws for invalid string', () {
      expect(() => Pick('invalid').asSpeedOrThrow(), throwsA(isA<PickException>()));
    });

    test('asSpeedOrThrow throws for non-string non-Speed', () {
      expect(() => Pick(42).asSpeedOrThrow(), throwsA(isA<PickException>()));
    });

    test('asSpeedOrNull returns null for null value', () {
      expect(Pick(null).asSpeedOrNull(), isNull);
    });

    test('asSpeedOrNull returns null for invalid value', () {
      expect(Pick('notaspeed').asSpeedOrNull(), isNull);
    });

    test('asSpeedOrNull returns Speed for valid string', () {
      expect(Pick('blitz').asSpeedOrNull(), Speed.blitz);
    });
  });
}
