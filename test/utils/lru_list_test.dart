import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/utils/lru_list.dart';

void main() {
  group('LRUList', () {
    test('stores values in insertion order', () {
      final lru = LRUList<int>(capacity: 5);
      lru.put(1);
      lru.put(2);
      lru.put(3);
      expect(lru.values.toList(), [1, 2, 3]);
    });

    test('evicts least recently added when capacity exceeded', () {
      final lru = LRUList<int>(capacity: 3);
      lru.put(1);
      lru.put(2);
      lru.put(3);
      lru.put(4);
      expect(lru.values.toList(), [2, 3, 4]);
    });

    test('evicts multiple items as more are added', () {
      final lru = LRUList<int>(capacity: 2);
      lru.put(1);
      lru.put(2);
      lru.put(3);
      lru.put(4);
      expect(lru.values.toList(), [3, 4]);
    });

    test('handles capacity of 1', () {
      final lru = LRUList<String>(capacity: 1);
      lru.put('a');
      expect(lru.values.toList(), ['a']);
      lru.put('b');
      expect(lru.values.toList(), ['b']);
    });

    test('clear removes all values', () {
      final lru = LRUList<int>(capacity: 5);
      lru.put(1);
      lru.put(2);
      lru.put(3);
      lru.clear();
      expect(lru.values.toList(), isEmpty);
    });

    test('can add values after clear', () {
      final lru = LRUList<int>(capacity: 3);
      lru.put(1);
      lru.put(2);
      lru.clear();
      lru.put(10);
      lru.put(20);
      expect(lru.values.toList(), [10, 20]);
    });

    test('values is empty on creation', () {
      final lru = LRUList<int>(capacity: 5);
      expect(lru.values.toList(), isEmpty);
    });

    test('works with non-primitive types', () {
      final lru = LRUList<List<int>>(capacity: 2);
      lru.put([1, 2]);
      lru.put([3, 4]);
      lru.put([5, 6]);
      expect(lru.values.toList(), [
        [3, 4],
        [5, 6],
      ]);
    });
  });
}
