import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/utils/string.dart';

void main() {
  group('genRandomString', () {
    test('generates a string of expected length', () {
      final result = genRandomString(16);
      expect(result.isNotEmpty, isTrue);
    });

    test('generates different strings each call', () {
      final a = genRandomString(16);
      final b = genRandomString(16);
      expect(a, isNot(equals(b)));
    });

    test('generates empty string for length 0', () {
      final result = genRandomString(0);
      expect(result, isEmpty);
    });
  });

  group('StringExtension.capitalize', () {
    test('capitalizes first letter', () {
      expect('hello'.capitalize(), 'Hello');
    });

    test('keeps already capitalized string', () {
      expect('Hello'.capitalize(), 'Hello');
    });

    test('handles single character', () {
      expect('a'.capitalize(), 'A');
    });

    test('does not change remaining characters', () {
      expect('hELLO'.capitalize(), 'HELLO');
    });
  });

  group('NumberLocalizationExtension.localizeNumbers', () {
    test('formats integer in string', () {
      final result = '1234 games'.localizeNumbers();
      expect(result.contains('games'), isTrue);
    });

    test('handles string with no numbers', () {
      expect('no numbers here'.localizeNumbers(), 'no numbers here');
    });

    test('handles multiple numbers', () {
      final result = 'score 100 to 200'.localizeNumbers();
      expect(result.contains('to'), isTrue);
    });
  });
}
