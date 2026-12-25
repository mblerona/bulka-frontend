import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:agroekoturizam/core/utils/date_range_format.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('mk');
    Intl.defaultLocale = 'mk';
  });

  test('a range in one month', () {
    expect(
      formatDateRange(DateTime(2026, 12, 12), DateTime(2026, 12, 15)),
      '12–15 декември',
    );
  });

  test('one day is written once, not "14–14"', () {
    expect(
      formatDateRange(DateTime(2026, 12, 14), DateTime(2026, 12, 14)),
      '14 декември',
    );
  });
}
