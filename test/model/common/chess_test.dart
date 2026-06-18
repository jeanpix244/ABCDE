import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';

void main() {
  group('SanMove', () {
    test('isCheck detects check', () {
      const move = SanMove('Nf3+', NormalMove(from: Square.g1, to: Square.f3));
      expect(move.isCheck, isTrue);
      expect(move.isCheckmate, isFalse);
    });

    test('isCheckmate detects checkmate', () {
      const move = SanMove('Qf7#', NormalMove(from: Square.d5, to: Square.f7));
      expect(move.isCheckmate, isTrue);
    });

    test('isCapture detects capture', () {
      const move = SanMove('Nxf3', NormalMove(from: Square.e5, to: Square.f3));
      expect(move.isCapture, isTrue);
    });

    test('isCastles detects kingside castling', () {
      const move = SanMove('O-O', NormalMove(from: Square.e1, to: Square.g1));
      expect(move.isCastles, isTrue);
    });

    test('isCastles detects queenside castling', () {
      const move = SanMove('O-O-O', NormalMove(from: Square.e1, to: Square.c1));
      expect(move.isCastles, isTrue);
    });

    test('isCastles returns false for regular moves', () {
      const move = SanMove('e4', NormalMove(from: Square.e2, to: Square.e4));
      expect(move.isCastles, isFalse);
    });

    test('normalizeUci returns king-takes-rook for standard castling', () {
      const move = SanMove('O-O', NormalMove(from: Square.e1, to: Square.g1));
      expect(move.normalizeUci(Variant.standard), 'e1h1');
    });

    test('normalizeUci returns original uci for chess960 castling', () {
      const move = SanMove('O-O', NormalMove(from: Square.e1, to: Square.g1));
      expect(move.normalizeUci(Variant.chess960), 'e1g1');
    });

    test('normalizeUci returns original uci for non-castling moves', () {
      const move = SanMove('e4', NormalMove(from: Square.e2, to: Square.e4));
      expect(move.normalizeUci(Variant.standard), 'e2e4');
    });

    test('isIrreversible returns true for checks', () {
      const move = SanMove('Nf3+', NormalMove(from: Square.g1, to: Square.f3));
      expect(move.isIrreversible(Variant.standard), isTrue);
    });

    test('isIrreversible returns true for captures in standard', () {
      const move = SanMove('Nxf3', NormalMove(from: Square.e5, to: Square.f3));
      expect(move.isIrreversible(Variant.standard), isTrue);
    });

    test('isIrreversible returns true for pawn moves in standard', () {
      const move = SanMove('e4', NormalMove(from: Square.e2, to: Square.e4));
      expect(move.isIrreversible(Variant.standard), isTrue);
    });

    test('isIrreversible returns false for captures in crazyhouse', () {
      const move = SanMove('Nxf3', NormalMove(from: Square.e5, to: Square.f3));
      expect(move.isIrreversible(Variant.crazyhouse), isFalse);
    });
  });

  group('normalizeUci', () {
    test('converts standard castling to king-takes-rook notation', () {
      expect(normalizeUci('e1c1'), 'e1a1');
      expect(normalizeUci('e1g1'), 'e1h1');
      expect(normalizeUci('e8c8'), 'e8a8');
      expect(normalizeUci('e8g8'), 'e8h8');
    });

    test('returns non-castling moves unchanged', () {
      expect(normalizeUci('e2e4'), 'e2e4');
      expect(normalizeUci('d7d5'), 'd7d5');
    });
  });

  group('fenToEpd', () {
    test('strips halfmove clock and fullmove number', () {
      expect(
        fenToEpd('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1'),
        'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
      );
    });

    test('handles position with en passant', () {
      expect(
        fenToEpd('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3 0 1'),
        'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq e3',
      );
    });
  });

  group('Variant', () {
    test('fromRule maps Rule to Variant', () {
      expect(Variant.fromRule(Rule.chess), Variant.standard);
      expect(Variant.fromRule(Rule.antichess), Variant.antichess);
      expect(Variant.fromRule(Rule.kingofthehill), Variant.kingOfTheHill);
      expect(Variant.fromRule(Rule.threecheck), Variant.threeCheck);
      expect(Variant.fromRule(Rule.atomic), Variant.atomic);
      expect(Variant.fromRule(Rule.horde), Variant.horde);
      expect(Variant.fromRule(Rule.racingKings), Variant.racingKings);
      expect(Variant.fromRule(Rule.crazyhouse), Variant.crazyhouse);
    });

    test('rule round-trips through fromRule', () {
      for (final variant in Variant.values) {
        if (variant == Variant.chess960 || variant == Variant.fromPosition) {
          expect(variant.rule, Rule.chess);
        } else {
          expect(Variant.fromRule(variant.rule), variant);
        }
      }
    });

    test('sideCanCastle returns correct values', () {
      expect(Variant.standard.sideCanCastle(Side.white), isTrue);
      expect(Variant.standard.sideCanCastle(Side.black), isTrue);
      expect(Variant.racingKings.sideCanCastle(Side.white), isFalse);
      expect(Variant.racingKings.sideCanCastle(Side.black), isFalse);
      expect(Variant.antichess.sideCanCastle(Side.white), isFalse);
      expect(Variant.antichess.sideCanCastle(Side.black), isFalse);
      expect(Variant.horde.sideCanCastle(Side.white), isFalse);
      expect(Variant.horde.sideCanCastle(Side.black), isTrue);
    });

    test('hasEnPassant', () {
      expect(Variant.standard.hasEnPassant, isTrue);
      expect(Variant.racingKings.hasEnPassant, isFalse);
    });

    test('hasDropMoves', () {
      expect(Variant.crazyhouse.hasDropMoves, isTrue);
      expect(Variant.standard.hasDropMoves, isFalse);
    });

    test('isReadSupported', () {
      expect(Variant.standard.isReadSupported, isTrue);
      expect(Variant.chess960.isReadSupported, isTrue);
    });

    test('isPlaySupported', () {
      expect(Variant.standard.isPlaySupported, isTrue);
      expect(Variant.chess960.isPlaySupported, isTrue);
    });

    test('pgnName returns correct names', () {
      expect(Variant.standard.pgnName, 'Standard');
      expect(Variant.chess960.pgnName, 'Chess960');
      expect(Variant.antichess.pgnName, 'Antichess');
      expect(Variant.kingOfTheHill.pgnName, 'King of the Hill');
      expect(Variant.threeCheck.pgnName, 'Three Check');
      expect(Variant.atomic.pgnName, 'Atomic');
      expect(Variant.horde.pgnName, 'Horde');
      expect(Variant.racingKings.pgnName, 'Racing Kings');
      expect(Variant.crazyhouse.pgnName, 'Crazyhouse');
      expect(Variant.fromPosition.pgnName, 'From Position');
    });

    test('initialPosition returns correct position for standard', () {
      expect(Variant.standard.initialPosition, Chess.initial);
    });

    test('initialPosition throws for chess960', () {
      expect(() => Variant.chess960.initialPosition, throwsArgumentError);
    });

    test('initialPosition throws for fromPosition', () {
      expect(() => Variant.fromPosition.initialPosition, throwsArgumentError);
    });

    test('nameMap contains all variants', () {
      for (final variant in Variant.values) {
        expect(Variant.nameMap[variant.name], variant);
      }
    });
  });

  group('isPromotionPawnMove', () {
    test('returns true for pawn reaching 8th rank as white', () {
      final position = Chess.fromSetup(Setup.parseFen('8/4P3/8/8/8/8/8/4K2k w - - 0 1'));
      expect(
        isPromotionPawnMove(position, const NormalMove(from: Square.e7, to: Square.e8)),
        isTrue,
      );
    });

    test('returns true for pawn reaching 1st rank as black', () {
      final position = Chess.fromSetup(Setup.parseFen('4K2k/8/8/8/8/8/4p3/8 b - - 0 1'));
      expect(
        isPromotionPawnMove(position, const NormalMove(from: Square.e2, to: Square.e1)),
        isTrue,
      );
    });

    test('returns false if promotion is already set', () {
      final position = Chess.fromSetup(Setup.parseFen('8/4P3/8/8/8/8/8/4K2k w - - 0 1'));
      expect(
        isPromotionPawnMove(
          position,
          const NormalMove(from: Square.e7, to: Square.e8, promotion: Role.queen),
        ),
        isFalse,
      );
    });

    test('returns false for non-pawn moves', () {
      final position = Chess.fromSetup(Setup.parseFen('8/4N3/8/8/8/8/8/4K2k w - - 0 1'));
      expect(
        isPromotionPawnMove(position, const NormalMove(from: Square.e7, to: Square.d5)),
        isFalse,
      );
    });
  });

  group('LightOpening', () {
    test('serializes and deserializes correctly', () {
      const opening = LightOpening(eco: 'B00', name: 'Sicilian Defense');
      final json = opening.toJson();
      expect(json['eco'], 'B00');
      expect(json['name'], 'Sicilian Defense');

      final restored = LightOpening.fromJson(json);
      expect(restored.eco, 'B00');
      expect(restored.name, 'Sicilian Defense');
    });
  });

  group('Division', () {
    test('serializes and deserializes correctly', () {
      const division = Division(middlegame: 10, endgame: 25);
      final json = division.toJson();
      expect(json['middlegame'], 10);
      expect(json['endgame'], 25);

      final restored = Division.fromJson(json);
      expect(restored.middlegame, 10);
      expect(restored.endgame, 25);
    });

    test('handles null values', () {
      const division = Division();
      final json = division.toJson();
      final restored = Division.fromJson(json);
      expect(restored.middlegame, isNull);
      expect(restored.endgame, isNull);
    });
  });
}
