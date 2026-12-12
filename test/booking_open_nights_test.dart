import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/screens/booking_request_screen/booking_request_screen.dart';

void main() {
  // Open nights: Jan 10, 11, 12 and 15 (13 and 14 are taken).
  final open = {
    DateTime(2027, 1, 10),
    DateTime(2027, 1, 11),
    DateTime(2027, 1, 12),
    DateTime(2027, 1, 15),
  };

  test('check-in: only open nights', () {
    expect(isBookableDay(open, DateTime(2027, 1, 10), null), isTrue);
    expect(isBookableDay(open, DateTime(2027, 1, 13), null), isFalse);
    expect(isBookableDay(open, DateTime(2027, 1, 15, 9, 30), null), isTrue);
  });

  test('check-out: up to the first taken night, which can be the last day', () {
    final checkIn = DateTime(2027, 1, 10);
    expect(isBookableDay(open, DateTime(2027, 1, 11), checkIn), isTrue);
    // Nights 10, 11 and 12 are open; leaving on the 13th is fine.
    expect(isBookableDay(open, DateTime(2027, 1, 13), checkIn), isTrue);
    // Staying through the 13th isn't.
    expect(isBookableDay(open, DateTime(2027, 1, 14), checkIn), isFalse);
    expect(isBookableDay(open, DateTime(2027, 1, 16), checkIn), isFalse);
  });

  test('a day before the check-in can start again, if it is open', () {
    final checkIn = DateTime(2027, 1, 15);
    expect(isBookableDay(open, DateTime(2027, 1, 11), checkIn), isTrue);
    expect(isBookableDay(open, DateTime(2027, 1, 13), checkIn), isFalse);
  });

  test('allNightsOpen checks every night but not the check-out day', () {
    expect(
      allNightsOpen(open, DateTime(2027, 1, 10), DateTime(2027, 1, 13)),
      isTrue,
    );
    expect(
      allNightsOpen(open, DateTime(2027, 1, 12), DateTime(2027, 1, 16)),
      isFalse,
    );
  });
}
