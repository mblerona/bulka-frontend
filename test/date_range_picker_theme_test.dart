import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/core/theme/app_theme.dart';
import 'package:bulka_frontend/l10n/app_localizations.dart';
import 'package:bulka_frontend/widgets/date_range_picker_theme.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  // Both the Search Filters sheet and Booking Request open the picker with
  // this builder. Without it, "Датум на започнување" overflows the header
  // on narrow phones.
  for (final width in [320.0, 360.0, 412.0]) {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('the range picker header fits: ${locale.languageCode}, '
          '${width.toInt()} wide', (tester) async {
        const height = 740.0;
        await tester.binding.setSurfaceSize(Size(width, height));
        tester.view.physicalSize = Size(width, height);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2027, 1, 1),
                  lastDate: DateTime(2027, 12, 31),
                  currentDate: DateTime(2027, 1, 1),
                  builder: dateRangePickerTheme,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(find.byType(DateRangePickerDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
