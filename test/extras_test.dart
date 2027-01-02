import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/collections.dart';
import 'package:folio/features/library/domain/time_left.dart';

void main() {
  test('time left stops at the next chapter', () {
    final book = ['x' * 2000, 'x' * 500, 'x' * 9000];
    expect(minutesLeft(book, {0, 2}, 0, 0), 3);
    expect(minutesLeft(book, {0, 2}, 0, 1600), 1);
    expect(minutesLeft(book, {0, 2}, 2, 0), 9);
    expect(timeLeftLabel(75), '1 h 15 min');
  });

  test('collections add, remove and survive bad data', () {
    var all = decodeCollections(null);
    all = withBook(all, 'Classics', 'a', true);
    all = withBook(all, 'Classics', 'b', true);
    all = withBook(all, 'Classics', 'a', false);
    expect(decodeCollections(encodeCollections(all))['Classics']?.toList(), ['b']);
    expect(decodeCollections('not json').isEmpty, true);
  });
}
