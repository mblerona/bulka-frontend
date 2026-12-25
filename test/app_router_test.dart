import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:agroekoturizam/blocs/public_listings/public_listings_bloc.dart';
import 'package:agroekoturizam/blocs/search/search_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/l10n/app_locale.dart';
import 'package:agroekoturizam/core/routing/app_router.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:agroekoturizam/main.dart';
import 'package:agroekoturizam/screens/booking_request_screen/booking_request_screen.dart';
import 'package:agroekoturizam/screens/chat_list_screen/chat_list_screen.dart';
import 'package:agroekoturizam/screens/listing_details_screen/listing_details_screen.dart';
import 'package:agroekoturizam/screens/map_view_screen/map_view_screen.dart';
import 'package:agroekoturizam/screens/register_screen/register_screen.dart';
import 'package:agroekoturizam/screens/reservation_confirmation_screen/reservation_confirmation_screen.dart';
import 'package:agroekoturizam/screens/route_not_found_screen/route_not_found_screen.dart';
import 'package:agroekoturizam/screens/search_results_screen/search_results_screen.dart';
import 'package:agroekoturizam/screens/tourist_home_screen/tourist_home_screen.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(loadAppFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({'app.languageCode': 'mk'});
    AppLocale.apply(const Locale('mk'));
  });

  Future<GoRouter> pumpAt(WidgetTester tester, String location) async {
    await usePhoneScreen(tester);
    final router = createAppRouter(initialLocation: location);
    await tester.pumpWidget(AgroEkoTurizamApp(router: router));
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  /// A bloc from the running app.
  T bloc<T extends StateStreamableSource<Object?>>(WidgetTester tester) =>
      tester.element(find.byType(Navigator).first).read<T>();

  test('the app starts on Splash', () {
    final router = createAppRouter();
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.splash);
    router.dispose();
  });

  testWidgets('each tab keeps its own history', (tester) async {
    final router = await pumpAt(tester, AppRoutes.home);
    // From the fake backend (test_helpers.dart).
    router.push('${AppRoutes.home}/listings/test-farm-stay');
    await tester.pumpAndSettle();
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    expect(find.text('Ранчо на Ката'), findsOneWidget);

    await tapTab(tester, AppStrings.navTouristSearch);
    expect(find.byType(SearchResultsScreen), findsOneWidget);

    // Back on Home: still on the listing it was showing.
    await tapTab(tester, AppStrings.navTouristHome);
    expect(find.byType(ListingDetailsScreen), findsOneWidget);

    // Tapping the current tab again returns to its first screen.
    await tapTab(tester, AppStrings.navTouristHome);
    expect(find.byType(ListingDetailsScreen), findsNothing);
    expect(find.byType(TouristHomeScreen), findsOneWidget);
  });

  testWidgets('"Карта" on Search Results opens Map View in the Search tab', (
    tester,
  ) async {
    await pumpAt(tester, AppRoutes.search);
    await tester.tap(find.text(AppStrings.resultsMapButtonLabel));
    await tester.pumpAndSettle();
    expect(find.byType(MapViewScreen), findsOneWidget);
    expect(find.text(AppStrings.mapViewTitle), findsOneWidget);

    // The header's back arrow returns to the results.
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(SearchResultsScreen), findsOneWidget);
  });

  testWidgets('Listing Details shows the listing\'s reviews from the backend', (
    tester,
  ) async {
    await pumpAt(tester, '${AppRoutes.home}/listings/test-farm-stay');
    expect(find.byType(ListingDetailsScreen), findsOneWidget);
    // From the fake backend (test_helpers.dart).
    expect(find.text('Ана К.  ★★★★★'), findsOneWidget);
    expect(
      find.text('Прекрасен викенд, домаќините се одлични.'),
      findsOneWidget,
    );
    // No author name sent.
    expect(
      find.text('${AppStrings.detailsReviewAnonymousAuthor}  ★★★★'),
      findsOneWidget,
    );
  });

  testWidgets('Messages tab opens the chat list full screen', (tester) async {
    await pumpAt(tester, AppRoutes.home);
    await tapTab(tester, AppStrings.navMessages);
    expect(find.byType(ChatListScreen), findsOneWidget);
  });

  testWidgets('after booking, the Home tab no longer shows the booking form', (
    tester,
  ) async {
    await usePhoneScreen(tester);
    // resetTabThenGo uses the app-wide router, as the booking screen does.
    appRouter.go(AppRoutes.home);
    await tester.pumpWidget(AgroEkoTurizamApp(router: appRouter));
    await tester.pumpAndSettle();
    // A backend listing with a nightly item (fake backend).
    appRouter.go('${AppRoutes.home}/listings/test-farm-stay/book');
    await tester.pumpAndSettle();
    expect(find.byType(BookingRequestScreen), findsOneWidget);
    final listing = bloc<PublicListingsBloc>(
      tester,
    ).state.detailsFor('test-farm-stay')!.toBookingListing()!;

    final reservations = bloc<ReservationsBloc>(tester)
      ..add(
        ReservationRequested(
          listing: listing,
          guestId: 'u1',
          guestName: 'Test',
          startDate: DateTime.now().add(const Duration(days: 30)),
          endDate: DateTime.now().add(const Duration(days: 32)),
          guestCount: 1,
        ),
      );
    await tester.pump();
    resetTabThenGo(
      AppRoutes.home,
      AppRoutes.reservationConfirmation(reservations.state.lastCreated!.id),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ReservationConfirmationScreen), findsOneWidget);

    await tapTab(tester, AppStrings.navTouristHome);
    expect(find.byType(BookingRequestScreen), findsNothing);
    expect(find.byType(TouristHomeScreen), findsOneWidget);
  });

  testWidgets('an unknown listing shows Not Found', (tester) async {
    await pumpAt(tester, '${AppRoutes.home}/listings/does-not-exist');
    expect(find.byType(RouteNotFoundScreen), findsOneWidget);
  });

  testWidgets('a listing without a nightly item has no booking form', (
    tester,
  ) async {
    await pumpAt(
      tester,
      '${AppRoutes.home}/listings/test-cheese-workshop/book',
    );
    expect(find.byType(BookingRequestScreen), findsNothing);
    expect(find.byType(RouteNotFoundScreen), findsOneWidget);
  });

  testWidgets('a Home category opens Search Results for that category', (
    tester,
  ) async {
    await pumpAt(tester, AppRoutes.home);
    await tester.tap(find.text('Сместување'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchResultsScreen), findsOneWidget);
    expect(bloc<SearchBloc>(tester).state.filter.categoryId, 'c1');
    // The fake backend's listings.
    expect(find.text('Ранчо на Ката'), findsOneWidget);
  });

  testWidgets('an unknown path shows Not Found', (tester) async {
    await pumpAt(tester, '/no/such/page');
    expect(find.byType(RouteNotFoundScreen), findsOneWidget);
  });

  testWidgets('Terms without sign-up data goes back to Register', (
    tester,
  ) async {
    await pumpAt(tester, AppRoutes.registerTerms);
    expect(find.byType(RegisterScreen), findsOneWidget);
  });
}
