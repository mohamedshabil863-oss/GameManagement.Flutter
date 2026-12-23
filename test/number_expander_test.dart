import 'package:flutter_test/flutter_test.dart';
import 'package:management_app/import_bindings.dart';

void main() {
  group('NumberExpander', () {
    test('pads a single number to the digit count', () {
      expect(NumberExpander.expand(mode: BookingMode.book, digits: 3, start: '7'), ['007']);
    });

    test('expands a range', () {
      expect(
        NumberExpander.expand(mode: BookingMode.range, digits: 2, start: '08', end: '11'),
        ['08', '09', '10', '11'],
      );
    });

    test('rejects a START that is not a number', () {
      expect(
        () => NumberExpander.expand(mode: BookingMode.book, digits: 3, start: '1a'),
        throwsFormatException,
      );
    });

    test('rejects an END before START', () {
      expect(
        () => NumberExpander.expand(mode: BookingMode.range, digits: 3, start: '200', end: '100'),
        throwsFormatException,
      );
    });
  });
}
