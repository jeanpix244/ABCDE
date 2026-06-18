import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess960.dart';

void main() {
  group('chess960Position', () {
    test('returns a valid position for index 0', () {
      final position = chess960Position(0);
      expect(position.board.occupied.isNotEmpty, isTrue);
      expect(position.turn, Side.white);
    });

    test('returns a valid position for index 518 (standard chess)', () {
      final position = chess960Position(518);
      final board = position.board;
      expect(board.roleAt(Square.a1), Role.rook);
      expect(board.roleAt(Square.b1), Role.knight);
      expect(board.roleAt(Square.c1), Role.bishop);
      expect(board.roleAt(Square.d1), Role.queen);
      expect(board.roleAt(Square.e1), Role.king);
      expect(board.roleAt(Square.f1), Role.bishop);
      expect(board.roleAt(Square.g1), Role.knight);
      expect(board.roleAt(Square.h1), Role.rook);
    });

    test('returns a valid position for last index (959)', () {
      final position = chess960Position(959);
      expect(position.board.occupied.isNotEmpty, isTrue);
    });

    test('throws for negative index', () {
      expect(() => chess960Position(-1), throwsArgumentError);
    });

    test('throws for index >= 960', () {
      expect(() => chess960Position(960), throwsArgumentError);
    });

    test('each position has exactly one king per side', () {
      for (int i = 0; i < 960; i++) {
        final position = chess960Position(i);
        expect(position.board.kings.size, 2, reason: 'Position $i should have 2 kings');
      }
    });

    test('each position has 16 pieces per side', () {
      for (int i = 0; i < 960; i++) {
        final position = chess960Position(i);
        expect(
          position.board.bySide(Side.white).size,
          16,
          reason: 'Position $i white should have 16 pieces',
        );
        expect(
          position.board.bySide(Side.black).size,
          16,
          reason: 'Position $i black should have 16 pieces',
        );
      }
    });

    test('bishops are on opposite colored squares', () {
      for (int i = 0; i < 960; i++) {
        final position = chess960Position(i);
        final whiteBishops = position.board.bySide(Side.white) & position.board.bishops;
        final squares = whiteBishops.squares.toList();
        expect(squares.length, 2, reason: 'Position $i should have 2 white bishops');
        final file0 = squares[0].file.value;
        final file1 = squares[1].file.value;
        expect(
          file0 % 2 != file1 % 2,
          isTrue,
          reason: 'Position $i bishops should be on opposite-colored squares',
        );
      }
    });

    test('king is between the two rooks', () {
      for (int i = 0; i < 960; i++) {
        final position = chess960Position(i);
        final whiteRooks = (position.board.bySide(Side.white) & position.board.rooks).squares
            .toList();
        final whiteKing = (position.board.bySide(Side.white) & position.board.kings).squares
            .toList();
        expect(whiteRooks.length, 2, reason: 'Position $i should have 2 white rooks');
        expect(whiteKing.length, 1, reason: 'Position $i should have 1 white king');
        final kingFile = whiteKing[0].file.value;
        final rookFiles = [whiteRooks[0].file.value, whiteRooks[1].file.value]..sort();
        expect(
          kingFile > rookFiles[0] && kingFile < rookFiles[1],
          isTrue,
          reason: 'Position $i king should be between rooks',
        );
      }
    });
  });

  group('randomChess960Position', () {
    test('returns a valid position', () {
      final position = randomChess960Position();
      expect(position.board.occupied.isNotEmpty, isTrue);
      expect(position.turn, Side.white);
    });
  });
}
