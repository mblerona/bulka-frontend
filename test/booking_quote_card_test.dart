import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/blocs/app_bloc_providers.dart';
import 'package:agroekoturizam/core/theme/app_theme.dart';
import 'package:agroekoturizam/l10n/app_localizations.dart';
import 'package:agroekoturizam/models/booking_quote.dart';
import 'package:agroekoturizam/screens/booking_request_screen/booking_request_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  const policy = CancellationPolicy(
    names: {
      'mk': 'Откажување до почетокот',
      'en': 'Cancellation before the start',
    },
    refundTiers: [
      RefundTier(hoursBeforeStart: 72, percentage: 100),
      RefundTier(hoursBeforeStart: 0, percentage: 50),
    ],
  );
  final sameNights = BookingQuote(
    fingerprint: 'FP',
    total: 2000,
    nights: [
      QuoteNight(date: DateTime(2026, 12, 20), amount: 1000),
      QuoteNight(date: DateTime(2026, 12, 21), amount: 1000),
    ],
    cancellation: policy,
  );
  final mixedNights = BookingQuote(
    fingerprint: 'FP',
    total: 125500,
    nights: [
      QuoteNight(date: DateTime(2026, 12, 30), amount: 41500),
      QuoteNight(date: DateTime(2026, 12, 31), amount: 84000),
    ],
    cancellation: policy,
  );

  Future<void> pump(
    WidgetTester tester,
    Locale locale,
    BookingQuote quote, {
    bool changed = false,
  }) async {
    const size = Size(320, 740);
    await tester.binding.setSurfaceSize(size);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      AppBlocProviders(
        initialLocale: locale,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: BookingQuoteCard(quote: quote, changed: changed),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a narrow phone: ${locale.languageCode}', (tester) async {
      await pump(tester, locale, mixedNights, changed: true);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('one price for every night: price x nights, total, terms', (
    tester,
  ) async {
    await pump(tester, const Locale('mk'), sameNights);
    // The thousands separator depends on the language, so only the rest
    // is checked.
    expect(find.textContaining(' ден. x 2 ноќи'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^2.000 ден\.$')), findsNWidgets(2));
    expect(find.text('Откажување до почетокот'), findsOneWidget);
    expect(
      find.text('100% поврат ако откажете најмалку 72 ч. пред почетокот'),
      findsOneWidget,
    );
    expect(find.text('50% поврат ако откажете пред почетокот'), findsOneWidget);
  });

  testWidgets('different prices are listed by night, with the change note', (
    tester,
  ) async {
    await pump(tester, const Locale('mk'), mixedNights, changed: true);
    expect(find.text('30.12.2026'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^84.000 ден\.$')), findsOneWidget);
    expect(
      find.textContaining('Цената или условите се променија'),
      findsOneWidget,
    );
  });
}
