import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/models/booking_follow_up.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 12);

  Map<String, Object?> booking({
    String status = 'Confirmed',
    String mode = 'Itemized',
    List<Map<String, Object?>> items = const [],
    Object? review,
    String? endUtc,
    String? deadline,
  }) => {
    'id': 'b1',
    'status': status,
    'mode': mode,
    'version': 4,
    'endUtc': endUtc,
    'providerGuestReview': review,
    'reviewDeadlineUtc': deadline,
    'items': items,
  };

  test('an item whose end has passed awaits its outcome', () {
    final f = BookingFollowUp.fromJson(
      booking(
        items: [
          {'id': 'i1', 'version': 2, 'endUtc': '2026-12-14T13:00:00Z'},
          {'id': 'i2', 'version': 1, 'endUtc': '2026-12-20T13:00:00Z'},
        ],
      ),
    )!;
    expect(f.version, 4);
    expect(f.itemsAwaitingOutcome(now).map((i) => i.id), ['i1']);
    expect(f.awaitsOutcome(now), isTrue);
    expect(f.canRateGuest(now), isFalse);
  });

  test('nothing to record before the end, or once recorded', () {
    final early = BookingFollowUp.fromJson(
      booking(
        items: [
          {'id': 'i1', 'endUtc': '2026-12-20T13:00:00Z'},
        ],
      ),
    )!;
    expect(early.awaitsOutcome(now), isFalse);
    final recorded = BookingFollowUp.fromJson(
      booking(
        items: [
          {'id': 'i1', 'endUtc': '2026-12-14T13:00:00Z', 'outcome': 'NoShow'},
        ],
      ),
    )!;
    expect(recorded.awaitsOutcome(now), isFalse);
  });

  test('a completed item can be rated until its deadline', () {
    Map<String, Object?> item(String deadline, {Object? review}) => {
      'id': 'i1',
      'outcome': 'Completed',
      'reviewDeadlineUtc': deadline,
      'providerGuestReview': review,
    };
    expect(
      BookingFollowUp.fromJson(
        booking(status: 'Completed', items: [item('2026-12-20T00:00:00Z')]),
      )!.canRateGuest(now),
      isTrue,
    );
    expect(
      BookingFollowUp.fromJson(
        booking(status: 'Completed', items: [item('2026-12-01T00:00:00Z')]),
      )!.canRateGuest(now),
      isFalse,
    );
    final rated = BookingFollowUp.fromJson(
      booking(
        status: 'Completed',
        items: [
          item('2026-12-20T00:00:00Z', review: {'rating': 5}),
        ],
      ),
    )!;
    expect(rated.canRateGuest(now), isFalse);
    expect(rated.guestRated, isTrue);
  });

  test('a booking that isn\'t itemized is completed as a whole', () {
    final f = BookingFollowUp.fromJson(
      booking(mode: 'Simple', endUtc: '2026-12-15T09:00:00Z'),
    )!;
    expect(f.canCompleteWhole(now), isTrue);
    // Only within a day after the end.
    expect(f.canCompleteWhole(now.add(const Duration(days: 2))), isFalse);
    final done = BookingFollowUp.fromJson(
      booking(mode: 'Simple', status: 'Completed'),
    )!;
    expect(done.canRateWhole(now), isTrue);
  });
}
