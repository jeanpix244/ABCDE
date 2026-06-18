import 'package:deep_pick/deep_pick.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/id.dart';

void main() {
  group('StringId', () {
    test('wraps a string value', () {
      const id = StringId('hello');
      expect(id.value, 'hello');
      expect(id.length, 5);
    });

    test('fromJson constructs from dynamic', () {
      final id = StringId.fromJson('abc');
      expect(id.value, 'abc');
    });

    test('toJson returns the string', () {
      const id = StringId('test');
      expect(id.toJson(), 'test');
    });

    test('startsWith delegates to underlying string', () {
      const id = StringId('lichess');
      expect(id.startsWith('li'), isTrue);
      expect(id.startsWith('ch'), isFalse);
    });
  });

  group('GameAnyId', () {
    test('accepts 8-character game id', () {
      final id = GameAnyId('abcdefgh');
      expect(id.isGameId, isTrue);
      expect(id.isFullId, isFalse);
      expect(id.gameId.value, 'abcdefgh');
      expect(id.gameFullId, isNull);
    });

    test('accepts 12-character full id', () {
      final id = GameAnyId('abcdefgh1234');
      expect(id.isFullId, isTrue);
      expect(id.isGameId, isFalse);
      expect(id.gameId.value, 'abcdefgh');
      expect(id.gameFullId, isNotNull);
      expect(id.gameFullId!.value, 'abcdefgh1234');
    });

    test('fromJson constructs from dynamic', () {
      final id = GameAnyId.fromJson('abcdefgh');
      expect(id.value, 'abcdefgh');
    });
  });

  group('GameId', () {
    test('validates 8-character alphanumeric ids', () {
      const id = GameId('abcd1234');
      expect(id.isValid, isTrue);
    });

    test('rejects ids with special characters', () {
      const id = GameId('abc!defg');
      expect(id.isValid, isFalse);
    });

    test('fromJson constructs from dynamic', () {
      final id = GameId.fromJson('abcdefgh');
      expect(id.value, 'abcdefgh');
    });
  });

  group('GameFullId', () {
    test('fromJson constructs from dynamic', () {
      final id = GameFullId.fromJson('abcdefgh1234');
      expect(id.value, 'abcdefgh1234');
    });
  });

  group('GamePlayerId', () {
    test('fromJson constructs from dynamic', () {
      final id = GamePlayerId.fromJson('abcd');
      expect(id.value, 'abcd');
    });
  });

  group('UserId', () {
    test('lowercases username', () {
      final id = UserId.fromUserName('DrNykterstein');
      expect(id.value, 'drnykterstein');
    });

    test('fromJson constructs from dynamic', () {
      final id = UserId.fromJson('testuser');
      expect(id.value, 'testuser');
    });
  });

  group('ChallengeId', () {
    test('validates 8-character alphanumeric ids', () {
      const id = ChallengeId('abcd1234');
      expect(id.isValid, isTrue);
    });

    test('rejects ids with special characters', () {
      const id = ChallengeId('abc!defg');
      expect(id.isValid, isFalse);
    });
  });

  group('PuzzleId', () {
    test('fromJson constructs from dynamic', () {
      final id = PuzzleId.fromJson('pzl123');
      expect(id.value, 'pzl123');
    });
  });

  group('IDPick extensions', () {
    test('asStringIdOrThrow returns StringId for string value', () {
      expect(Pick('abc').asStringIdOrThrow().value, 'abc');
    });

    test('asStringIdOrThrow throws for non-string', () {
      expect(() => Pick(123).asStringIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asStringIdOrNull returns null for null value', () {
      expect(Pick(null).asStringIdOrNull(), isNull);
    });

    test('asUserIdOrThrow returns UserId for string value', () {
      expect(Pick('testuser').asUserIdOrThrow().value, 'testuser');
    });

    test('asUserIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asUserIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asUserIdOrNull returns null for null value', () {
      expect(Pick(null).asUserIdOrNull(), isNull);
    });

    test('asGameIdOrThrow returns GameId for string value', () {
      expect(Pick('abcdefgh').asGameIdOrThrow().value, 'abcdefgh');
    });

    test('asGameIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asGameIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asGameIdOrNull returns null for null value', () {
      expect(Pick(null).asGameIdOrNull(), isNull);
    });

    test('asGameFullIdOrThrow returns GameFullId for string value', () {
      expect(Pick('abcdefgh1234').asGameFullIdOrThrow().value, 'abcdefgh1234');
    });

    test('asGameFullIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asGameFullIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asGameFullIdOrNull returns null for null value', () {
      expect(Pick(null).asGameFullIdOrNull(), isNull);
    });

    test('asPuzzleIdOrThrow returns PuzzleId for string value', () {
      expect(Pick('pzl123').asPuzzleIdOrThrow().value, 'pzl123');
    });

    test('asPuzzleIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asPuzzleIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asPuzzleIdOrNull returns null for null value', () {
      expect(Pick(null).asPuzzleIdOrNull(), isNull);
    });

    test('asChallengeIdOrThrow returns ChallengeId for string value', () {
      expect(Pick('ch123456').asChallengeIdOrThrow().value, 'ch123456');
    });

    test('asChallengeIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asChallengeIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asChallengeIdOrNull returns null for null value', () {
      expect(Pick(null).asChallengeIdOrNull(), isNull);
    });

    test('asBroadcastTournamentIdOrThrow returns id for string', () {
      expect(Pick('bt123').asBroadcastTournamentIdOrThrow().value, 'bt123');
    });

    test('asBroadcastTournamentIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asBroadcastTournamentIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asBroadcastTournamentIdOrNull returns null for null', () {
      expect(Pick(null).asBroadcastTournamentIdOrNull(), isNull);
    });

    test('asBroadcastRoundIdOrThrow returns id for string', () {
      expect(Pick('br123').asBroadcastRoundIdOrThrow().value, 'br123');
    });

    test('asBroadcastRoundIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asBroadcastRoundIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asBroadcastRoundIdOrNull returns null for null', () {
      expect(Pick(null).asBroadcastRoundIdOrNull(), isNull);
    });

    test('asBroadcastGameIdOrThrow returns id for string', () {
      expect(Pick('bg123').asBroadcastGameIdOrThrow().value, 'bg123');
    });

    test('asBroadcastGameIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asBroadcastGameIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asBroadcastGameIdOrNull returns null for null', () {
      expect(Pick(null).asBroadcastGameIdOrNull(), isNull);
    });

    test('asTeamIdOrThrow returns TeamId for string', () {
      expect(Pick('team1').asTeamIdOrThrow().value, 'team1');
    });

    test('asTeamIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asTeamIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asTeamIdOrNull returns null for null', () {
      expect(Pick(null).asTeamIdOrNull(), isNull);
    });

    test('asStudyIdOrThrow returns StudyId for string', () {
      expect(Pick('study1').asStudyIdOrThrow().value, 'study1');
    });

    test('asStudyIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asStudyIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asTournamentIdOrThrow returns TournamentId for string', () {
      expect(Pick('t123').asTournamentIdOrThrow().value, 't123');
    });

    test('asTournamentIdOrThrow throws for non-string', () {
      expect(() => Pick(42).asTournamentIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asFideIdOrThrow returns FideId for non-zero int', () {
      expect(Pick(12345).asFideIdOrThrow().value, 12345);
    });

    test('asFideIdOrThrow throws for zero', () {
      expect(() => Pick(0).asFideIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asFideIdOrThrow throws for non-int', () {
      expect(() => Pick('abc').asFideIdOrThrow(), throwsA(isA<PickException>()));
    });

    test('asFideIdOrNull returns null for null', () {
      expect(Pick(null).asFideIdOrNull(), isNull);
    });
  });
}
