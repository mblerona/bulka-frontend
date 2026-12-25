import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/core/routing/app_router.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:agroekoturizam/main.dart';
import 'package:agroekoturizam/screens/login_screen/login_screen.dart';

void main() {
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.clearAllTestValues();
  });

  testWidgets('first launch uses the phone language when supported', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [
      Locale('de'),
      Locale('sq'),
    ];
    expect(await LocaleBloc.loadInitialLocale(), const Locale('sq'));
  });

  testWidgets('first launch falls back to Macedonian', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.localesTestValue = const [Locale('de')];
    expect(await LocaleBloc.loadInitialLocale(), const Locale('mk'));
  });

  testWidgets('a saved choice wins over the phone language', (tester) async {
    SharedPreferences.setMockInitialValues({'app.languageCode': 'en'});
    tester.platformDispatcher.localesTestValue = const [Locale('sq')];
    expect(await LocaleBloc.loadInitialLocale(), const Locale('en'));
  });

  testWidgets('switching updates open screens, keeps history, is saved', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'app.languageCode': 'mk'});
    final router = createAppRouter(initialLocation: AppRoutes.splash);
    await tester.pumpWidget(
      AgroEkoTurizamApp(router: router, initialLocale: const Locale('mk')),
    );
    router.push(AppRoutes.login);
    await tester.pumpAndSettle();
    expect(find.text('НАЈАВИ СЕ'), findsOneWidget);

    tester
        .element(find.byType(LoginScreen))
        .read<LocaleBloc>()
        .add(const LanguageChanged('EN'));
    await tester.pumpAndSettle();

    expect(find.text('LOG IN'), findsOneWidget);
    expect(find.text('НАЈАВИ СЕ'), findsNothing);
    expect(router.canPop(), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('app.languageCode'), 'en');
  });
}
