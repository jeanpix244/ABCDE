import 'dart:ui' show Color, Locale;

import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/uci.dart';
import 'package:lichess_mobile/src/utils/json.dart';

void main() {
  group('decodeObjectList', () {
    test('maps a list of JSON objects', () {
      final json = [
        {'name': 'Alice'},
        {'name': 'Bob'},
      ];
      final result = decodeObjectList<String>(json, mapper: (obj) => obj['name'] as String);
      expect(result.length, 2);
      expect(result[0], 'Alice');
      expect(result[1], 'Bob');
    });

    test('filters out null mapped values', () {
      final json = [
        {'name': 'Alice'},
        {'name': null},
        {'name': 'Bob'},
      ];
      final result = decodeObjectList<String>(json, mapper: (obj) => obj['name'] as String?);
      expect(result.length, 2);
    });

    test('throws for non-list input', () {
      expect(() => decodeObjectList<String>('not a list', mapper: (obj) => ''), throwsException);
    });

    test('throws for non-object elements', () {
      final json = ['string1', 'string2'];
      expect(() => decodeObjectList<String>(json, mapper: (obj) => ''), throwsException);
    });
  });

  group('LocaleConverter', () {
    const converter = LocaleConverter();

    test('fromJson returns null for null', () {
      expect(converter.fromJson(null), isNull);
    });

    test('fromJson creates Locale from map', () {
      final locale = converter.fromJson(const {'languageCode': 'en', 'countryCode': 'US'});
      expect(locale, isNotNull);
      expect(locale!.languageCode, 'en');
      expect(locale.countryCode, 'US');
    });

    test('fromJson handles locale with scriptCode', () {
      final locale = converter.fromJson({
        'languageCode': 'zh',
        'countryCode': 'CN',
        'scriptCode': 'Hans',
      });
      expect(locale, isNotNull);
      expect(locale!.languageCode, 'zh');
      expect(locale.scriptCode, 'Hans');
    });

    test('toJson returns null for null locale', () {
      expect(converter.toJson(null), isNull);
    });

    test('toJson serializes locale to map', () {
      const locale = Locale('en', 'US');
      final json = converter.toJson(locale);
      expect(json, isNotNull);
      expect(json!['languageCode'], 'en');
      expect(json['countryCode'], 'US');
    });

    test('round-trips through fromJson/toJson', () {
      const locale = Locale('fr', 'FR');
      final json = converter.toJson(locale);
      final restored = converter.fromJson(json);
      expect(restored!.languageCode, 'fr');
      expect(restored.countryCode, 'FR');
    });
  });

  group('ColorConverter', () {
    const converter = ColorConverter();

    test('fromJson returns null for null', () {
      expect(converter.fromJson(null), isNull);
    });

    test('fromJson creates Color from map', () {
      final color = converter.fromJson({'a': 1.0, 'r': 0.5, 'g': 0.3, 'b': 0.1});
      expect(color, isNotNull);
      expect(color!.a, closeTo(1.0, 0.01));
      expect(color.r, closeTo(0.5, 0.01));
      expect(color.g, closeTo(0.3, 0.01));
      expect(color.b, closeTo(0.1, 0.01));
    });

    test('toJson returns null for null color', () {
      expect(converter.toJson(null), isNull);
    });

    test('toJson serializes color to map', () {
      const color = Color.from(alpha: 1.0, red: 0.5, green: 0.3, blue: 0.1);
      final json = converter.toJson(color);
      expect(json, isNotNull);
      expect(json!['a'] as double, closeTo(1.0, 0.01));
      expect(json['r'] as double, closeTo(0.5, 0.01));
    });

    test('round-trips through fromJson/toJson', () {
      const original = Color.from(alpha: 0.8, red: 0.2, green: 0.4, blue: 0.6);
      final json = converter.toJson(original);
      final restored = converter.fromJson(json);
      expect(restored!.a, closeTo(original.a, 0.01));
      expect(restored.r, closeTo(original.r, 0.01));
      expect(restored.g, closeTo(original.g, 0.01));
      expect(restored.b, closeTo(original.b, 0.01));
    });
  });

  group('UciExtension on Pick', () {
    test('asUciCharPairOrThrow parses valid UciCharPair', () {
      final pair = Pick('#\$').asUciCharPairOrThrow();
      expect(pair, isA<UciCharPair>());
    });

    test('asUciCharPairOrNull returns null for null', () {
      expect(Pick(null).asUciCharPairOrNull(), isNull);
    });

    test('asUciPathOrThrow parses valid UciPath', () {
      final path = Pick('').asUciPathOrThrow();
      expect(path, UciPath.empty);
    });

    test('asUciPathOrNull returns null for null', () {
      expect(Pick(null).asUciPathOrNull(), isNull);
    });
  });

  group('TimeExtension on Pick', () {
    test('asDateTimeFromMillisecondsOrThrow parses int millis', () {
      final dt = Pick(1000000).asDateTimeFromMillisecondsOrThrow();
      expect(dt, DateTime.fromMillisecondsSinceEpoch(1000000));
    });

    test('asDateTimeFromMillisecondsOrThrow returns DateTime value', () {
      final now = DateTime.now();
      expect(Pick(now).asDateTimeFromMillisecondsOrThrow(), now);
    });

    test('asDateTimeFromMillisecondsOrThrow throws for string', () {
      expect(
        () => Pick('not a date').asDateTimeFromMillisecondsOrThrow(),
        throwsA(isA<PickException>()),
      );
    });

    test('asDateTimeFromMillisecondsOrNull returns null for null', () {
      expect(Pick(null).asDateTimeFromMillisecondsOrNull(), isNull);
    });

    test('asDurationFromMinutesOrThrow parses int minutes', () {
      expect(Pick(5).asDurationFromMinutesOrThrow(), const Duration(minutes: 5));
    });

    test('asDurationFromMinutesOrThrow returns Duration value', () {
      expect(
        Pick(const Duration(minutes: 3)).asDurationFromMinutesOrThrow(),
        const Duration(minutes: 3),
      );
    });

    test('asDurationFromMinutesOrThrow throws for string', () {
      expect(() => Pick('bad').asDurationFromMinutesOrThrow(), throwsA(isA<PickException>()));
    });

    test('asDurationFromMinutesOrNull returns null for null', () {
      expect(Pick(null).asDurationFromMinutesOrNull(), isNull);
    });

    test('asDurationFromSecondsOrThrow parses int seconds', () {
      expect(Pick(30).asDurationFromSecondsOrThrow(), const Duration(seconds: 30));
    });

    test('asDurationFromSecondsOrThrow parses double seconds', () {
      expect(Pick(1.5).asDurationFromSecondsOrThrow(), const Duration(milliseconds: 1500));
    });

    test('asDurationFromSecondsOrThrow returns Duration value', () {
      expect(
        Pick(const Duration(seconds: 10)).asDurationFromSecondsOrThrow(),
        const Duration(seconds: 10),
      );
    });

    test('asDurationFromSecondsOrThrow throws for string', () {
      expect(() => Pick('bad').asDurationFromSecondsOrThrow(), throwsA(isA<PickException>()));
    });

    test('asDurationFromSecondsOrNull returns null for null', () {
      expect(Pick(null).asDurationFromSecondsOrNull(), isNull);
    });

    test('asDurationFromCentiSecondsOrThrow parses int centiseconds', () {
      expect(Pick(100).asDurationFromCentiSecondsOrThrow(), const Duration(seconds: 1));
    });

    test('asDurationFromCentiSecondsOrThrow returns Duration value', () {
      expect(
        Pick(const Duration(seconds: 2)).asDurationFromCentiSecondsOrThrow(),
        const Duration(seconds: 2),
      );
    });

    test('asDurationFromCentiSecondsOrThrow throws for string', () {
      expect(() => Pick('bad').asDurationFromCentiSecondsOrThrow(), throwsA(isA<PickException>()));
    });

    test('asDurationFromCentiSecondsOrNull returns null for null', () {
      expect(Pick(null).asDurationFromCentiSecondsOrNull(), isNull);
    });

    test('asDurationFromMilliSecondsOrThrow parses int milliseconds', () {
      expect(Pick(500).asDurationFromMilliSecondsOrThrow(), const Duration(milliseconds: 500));
    });

    test('asDurationFromMilliSecondsOrThrow returns Duration value', () {
      expect(
        Pick(const Duration(milliseconds: 250)).asDurationFromMilliSecondsOrThrow(),
        const Duration(milliseconds: 250),
      );
    });

    test('asDurationFromMilliSecondsOrThrow throws for string', () {
      expect(() => Pick('bad').asDurationFromMilliSecondsOrThrow(), throwsA(isA<PickException>()));
    });

    test('asDurationFromMilliSecondsOrNull returns null for null', () {
      expect(Pick(null).asDurationFromMilliSecondsOrNull(), isNull);
    });
  });
}
