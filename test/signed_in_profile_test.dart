import 'package:agroekoturizam/screens/new_support_ticket_screen/new_support_ticket_screen.dart';
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:agroekoturizam/blocs/app_bloc_providers.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/blocs/search/search_bloc.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/network/recommendation_events.dart';
import 'package:agroekoturizam/core/theme/app_theme.dart';
import 'package:agroekoturizam/core/utils/date_range_format.dart';
import 'package:agroekoturizam/core/utils/price_format.dart';
import 'package:agroekoturizam/models/auth_user.dart';
import 'package:agroekoturizam/models/listing_search_filter.dart';
import 'package:agroekoturizam/models/public_listing.dart';
import 'package:agroekoturizam/screens/listing_details_screen/listing_details_screen.dart';
import 'package:agroekoturizam/screens/new_support_ticket_screen/new_support_ticket_screen.dart';
import 'package:agroekoturizam/screens/profile_screen/profile_screen.dart';
import 'package:agroekoturizam/screens/provider_dashboard_screen/provider_dashboard_screen.dart';
import 'package:agroekoturizam/screens/provider_offers_screen/provider_offers_screen.dart';
import 'package:agroekoturizam/screens/provider_profile_screen/provider_profile_screen.dart';
import 'package:agroekoturizam/screens/tourist_home_screen/tourist_home_screen.dart';
import 'package:agroekoturizam/screens/tourist_my_reservations_screen/tourist_my_reservations_screen.dart';
import 'package:agroekoturizam/screens/reservation_confirmation_screen/reservation_confirmation_screen.dart';
import 'package:agroekoturizam/screens/route_not_found_screen/route_not_found_screen.dart';
import 'package:agroekoturizam/screens/search_results_screen/search_results_screen.dart';
import 'package:agroekoturizam/screens/settings_screen/settings_screen.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/reservation_loader.dart';
import 'package:agroekoturizam/widgets/secondary_button.dart';

import 'test_helpers.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {
  /// The events screens sent.
  final added = <AuthEvent>[];

  @override
  void add(AuthEvent event) => added.add(event);
}

const _tourist = AuthUser(
  id: 'u1',
  email: 'ana@example.com',
  roles: ['Buyer'],
  firstName: 'Ана',
  lastName: 'Петровска',
  phone: '071 222 333',
);

const _provider = AuthUser(
  id: 'u2',
  email: 'marko@example.com',
  roles: ['Buyer', 'Provider'],
  firstName: 'Марко',
  lastName: 'Стојанов',
);

/// [states] are what the (mock) AuthBloc emits after the first frame.
Future<_MockAuthBloc> _pumpSignedIn(
  WidgetTester tester,
  AuthUser user,
  Widget screen, {
  Stream<AuthState> states = const Stream.empty(),
}) async {
  await usePhoneScreen(tester);
  final auth = _MockAuthBloc();
  whenListen(auth, states, initialState: AuthState(user: user));
  await tester.pumpWidget(
    AppBlocProviders(
      initialLocale: const Locale('mk'),
      // Replaces the real AuthBloc with one that already has a user.
      child: BlocProvider<AuthBloc>.value(
        value: auth,
        // The app's font, so text measures as it does in the app.
        child: MaterialApp(theme: AppTheme.lightTheme, home: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    // The dashboard formats reservation dates (done at startup in the app).
    await initializeDateFormatting();
  });

  testWidgets('Tourist Home greets the signed-in user', (tester) async {
    await _pumpSignedIn(tester, _tourist, const TouristHomeScreen());
    expect(find.textContaining('Ана'), findsWidgets);
    expect(find.textContaining('Јована'), findsNothing);
    // Top-level categories from the (fake) backend; sub-categories hidden.
    expect(find.text('Понуда на храна'), findsOneWidget);
    expect(find.text('Соби'), findsNothing);
  });

  testWidgets('Profile shows the signed-in user', (tester) async {
    await _pumpSignedIn(tester, _tourist, const ProfileScreen());
    expect(find.text('Ана Петровска'), findsWidgets);
    expect(find.text('ana@example.com'), findsWidgets);
    expect(find.text('071 222 333'), findsOneWidget);
    expect(find.textContaining('Јована'), findsNothing);
  });

  testWidgets('Profile: the email can\'t be edited, the name needs two parts', (
    tester,
  ) async {
    await _pumpSignedIn(tester, _tourist, const ProfileScreen());
    final email = tester.widget<TextField>(
      find.widgetWithText(TextField, 'ana@example.com'),
    );
    expect(email.readOnly, isTrue);
    expect(find.text(AppStrings.profileEmailReadOnlyHint), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Ана Петровска'),
      'Ана',
    );
    await tester.pump();
    final save = find.text(AppStrings.profileSaveButton);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    expect(find.text(AppStrings.profileNameNeedsBoth), findsOneWidget);
  });

  testWidgets('a signed-in user\'s new ticket goes to the backend', (
    tester,
  ) async {
    await _pumpSignedIn(
      tester,
      _tourist,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NewSupportTicketScreen(),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Не можам да откажам');
    await tester.enterText(fields.at(1), 'Копчето не работи.');
    await tester.pump();
    final sentBefore = FakeBackendAdapter.requests.length;
    final submit = find.text(AppStrings.newTicketSubmitButton);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    final post = FakeBackendAdapter.requests
        .skip(sentBefore)
        .singleWhere((r) => r.method == 'POST');
    expect(post.path, '/api/me/tickets');
    expect((post.data as Map)['type'], 'Booking');
    expect((post.data as Map)['subject'], 'Не можам да откажам');
    // Saved: back where the user came from.
    expect(find.byType(NewSupportTicketScreen), findsNothing);
  });

  testWidgets('Profile counts the Tourist\'s reservations', (
  testWidgets('Profile saves the name and phone on the backend', (
    tester,
  ) async {
    final states = StreamController<AuthState>();
    addTearDown(states.close);
    final auth = await _pumpSignedIn(
      tester,
      _tourist,
      const ProfileScreen(),
      states: states.stream,
    );
    // Email and city can't be changed here.
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields.map((f) => f.readOnly), [false, true, false, true]);

    PrimaryButton save() => tester.widget<PrimaryButton>(
      find.widgetWithText(PrimaryButton, AppStrings.profileSaveButton),
    );
    expect(save().onPressed, isNull);
    await tester.enterText(find.byType(TextField).at(2), '070 999 888');
    await tester.pump();
    await tester.ensureVisible(find.text(AppStrings.profileSaveButton));
    await tester.tap(find.text(AppStrings.profileSaveButton));
    await tester.pump();

    final sent = auth.added.single as AuthProfileUpdateRequested;
    expect(sent.fullName, 'Ана Петровска');
    expect(sent.phone, '070 999 888');

    // The backend answers: the change counts as saved.
    states.add(
      const AuthState(
        user: AuthUser(
          id: 'u1',
          email: 'ana@example.com',
          roles: ['Buyer'],
          firstName: 'Ана',
          lastName: 'Петровска',
          phone: '070999888',
        ),
        operation: AuthOperation.updateProfile,
        status: AuthOperationStatus.succeeded,
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text(AppStrings.profileSaved), findsOneWidget);
    expect(find.text('070999888'), findsOneWidget);
    expect(save().onPressed, isNull);
  });

  testWidgets('Profile counts the Tourist\'s reservations', (tester) async {
    await _pumpSignedIn(tester, _tourist, const ProfileScreen());
    // From the fake backend: confirmed and completed count, the one
    // cancelled by the guest doesn't.
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('My Reservations shows only the signed-in Tourist bookings', (
    tester,
  ) async {
    await _pumpSignedIn(tester, _tourist, const TouristMyReservationsScreen());
    final context = tester.element(find.byType(TouristMyReservationsScreen));
    final listings = context.read<ListingsBloc>().state;
    void book(String listingTitle, String guestId) {
      context.read<ReservationsBloc>().add(
        ReservationRequested(
          listing: listings.listings.firstWhere((l) => l.title == listingTitle),
          guestId: guestId,
          // Same name on purpose: ownership is by account, not by name.
          guestName: _tourist.fullName,
          startDate: DateTime.now().add(const Duration(days: 10)),
          endDate: DateTime.now().add(const Duration(days: 12)),
          guestCount: 2,
        ),
      );
    }

    book('Villa Zdravkovski', _tourist.id);
    book('Гостинска соба со појадок', 'someone-else');
    await tester.pumpAndSettle();

    expect(find.text('Villa Zdravkovski'), findsOneWidget);
    expect(find.text('Гостинска соба со појадок'), findsNothing);
  });

  testWidgets('My Reservations shows the bookings from the backend', (
    tester,
  ) async {
    // From the fake backend (test_helpers.dart).
    await _pumpSignedIn(tester, _tourist, const TouristMyReservationsScreen());
    expect(find.text('Куќа кај Мирка'), findsOneWidget);
    expect(find.text('Маврово'), findsOneWidget);
    expect(find.text('ПОТВРДЕНА'), findsOneWidget);
    // Completed: in the past tab. Cancelled: in neither, as before.
    expect(find.text('Винарија Попов'), findsNothing);
    expect(find.text('Откажана куќа'), findsNothing);

    await tester.tap(find.text(AppStrings.pastTabLabel));
    await tester.pumpAndSettle();
    expect(find.text('Винарија Попов'), findsOneWidget);
    expect(find.text('Куќа кај Мирка'), findsNothing);
  });

  testWidgets('a booking not loaded yet is loaded by its id', (tester) async {
    await _pumpSignedIn(
      tester,
      _tourist,
      ReservationLoader(
        reservationId: 'b1c2d3e4-0000-4000-8000-000000000009',
        builder: (reservation, listing) => ReservationConfirmationScreen(
          reservation: reservation,
          listing: listing,
          isDetailsView: true,
        ),
      ),
    );
    expect(find.byType(ReservationConfirmationScreen), findsOneWidget);
    expect(find.text('Соба во Галичник'), findsOneWidget);
    expect(find.text('#B1C2D3E4'), findsOneWidget);
    // 3 guests, from the booking's item.
    expect(
      find.text('3 ${AppStrings.reservationGuestsPlural}'),
      findsOneWidget,
    );
    // Only the backend's price (priceAmountSnapshot 3000): no service fee
    // and no averaged "price x nights" row.
    expect(find.text(AppStrings.totalLabel), findsOneWidget);
    expect(find.textContaining(RegExp(r'^3.000 ')), findsOneWidget);
    expect(find.text(AppStrings.serviceFeeLabel), findsNothing);
    expect(find.textContaining(' x 3 '), findsNothing);
    // Not confirmed yet: no conversation with the host.
    expect(find.text(AppStrings.bookingMessageHostButton), findsNothing);
  });

  testWidgets('an experience shows its date and time, and can be cancelled', (
    tester,
  ) async {
    await _pumpSignedIn(
      tester,
      _tourist,
      ReservationLoader(
        reservationId: 'b1c2d3e4-0000-4000-8000-000000000010',
        builder: (reservation, listing) => ReservationConfirmationScreen(
          reservation: reservation,
          listing: listing,
          isDetailsView: true,
        ),
      ),
    );
    // From the fake backend (test_helpers.dart), in this machine's time.
    final start = DateTime.parse('2027-07-10T08:00:00Z').toLocal();
    final end = DateTime.parse('2027-07-10T10:30:00Z').toLocal();
    final deadline = DateTime.parse('2027-07-09T08:00:00Z').toLocal();
    expect(find.text(AppStrings.bookingDetailsHeading), findsOneWidget);
    expect(find.text(AppStrings.reservationTimeLabel), findsOneWidget);
    expect(find.text(formatTimeRange(start, end)), findsOneWidget);
    expect(find.text(formatDateShort(start)), findsOneWidget);
    expect(find.text(AppStrings.checkInLabel), findsNothing);
    // No "price x nights" or service fee: just the total.
    expect(find.text(AppStrings.serviceFeeLabel), findsNothing);
    expect(find.textContaining(formatPrice(2600)), findsOneWidget);
    expect(
      find.text(
        AppStrings.cancelReservationDeadline(
          '${formatDateShort(deadline)}, ${formatTime(deadline)}',
        ),
      ),
      findsOneWidget,
    );

    // Confirmed: the Tourist can message the host.
    expect(find.text(AppStrings.bookingMessageHostButton), findsOneWidget);
    final cancelButton = find.widgetWithText(
      SecondaryButton,
      AppStrings.cancelReservationButton,
    );
    await tester.ensureVisible(cancelButton);
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.cancelReservationDialogTitle), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Се разболев');
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(AppStrings.cancelReservationButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.reservationCancelledMessage), findsOneWidget);
  });

  testWidgets('an unknown booking id shows Not Found', (tester) async {
    await _pumpSignedIn(
      tester,
      _tourist,
      ReservationLoader(
        reservationId: 'no-such-booking',
        builder: (reservation, listing) => const SizedBox(),
      ),
    );
    expect(find.byType(RouteNotFoundScreen), findsOneWidget);
  });

  group('recommendation events', () {
    Iterable<RequestOptions> sent(String path) =>
        FakeBackendAdapter.requests.where((r) => r.path == path);

    setUp(FakeBackendAdapter.requests.clear);

    testWidgets('opening a listing tells the backend', (tester) async {
      await _pumpSignedIn(
        tester,
        _tourist,
        ListingDetailsScreen(
          listing: PublicListing.fromSearchJson(
            Map<String, dynamic>.from(FakeBackendAdapter.fakeFarmStay),
          ),
        ),
      );
      final request = sent(RecommendationEvents.listingViewPath).single;
      expect(request.method, 'POST');
      expect(request.data, {'listingId': 'l1'});
    });

    testWidgets('each new search is sent once', (tester) async {
      await _pumpSignedIn(tester, _tourist, const SearchResultsScreen());
      // The empty starting search has nothing to send.
      expect(sent(RecommendationEvents.searchPath), isEmpty);

      final search = tester.element(find.byType(SearchResultsScreen));
      final filter = ListingSearchFilter()
        ..keyword = 'сирење'
        ..categoryId = 'c2';
      search.read<SearchBloc>().add(SearchFilterApplied(filter));
      await tester.pumpAndSettle();
      expect(sent(RecommendationEvents.searchPath).single.data, {
        'query': 'сирење',
        'categoryId': 'c2',
        'regionId': null,
        'municipalityId': null,
      });

      // Only the price changed: not another search for recommendations.
      search.read<SearchBloc>().add(
        SearchFilterApplied(filter.copy()..maxPrice = 5000),
      );
      await tester.pumpAndSettle();
      expect(sent(RecommendationEvents.searchPath), hasLength(1));

      search.read<SearchBloc>().add(
        SearchFilterApplied(filter.copy()..regionId = 'r1'),
      );
      await tester.pumpAndSettle();
      expect(sent(RecommendationEvents.searchPath), hasLength(2));
    });
  });

  testWidgets('Provider Dashboard greets the signed-in user', (tester) async {
    await _pumpSignedIn(tester, _provider, const ProviderDashboardScreen());
    expect(find.textContaining('Марко Стојанов'), findsOneWidget);
  });

  testWidgets('Provider Dashboard shows the bookings from the backend', (
    tester,
  ) async {
    // From the fake backend (test_helpers.dart), not the sample data.
    await _pumpSignedIn(tester, _provider, const ProviderDashboardScreen());
    expect(find.text('Ана Петрова'), findsOneWidget);
    expect(find.text(AppStrings.acceptReservationButton), findsOneWidget);
    expect(find.text('Петар Илиев'), findsOneWidget);
    expect(find.text(AppStrings.rateGuestButton), findsOneWidget);
    // Confirmed and upcoming: listed, without buttons.
    expect(
      find.text(AppStrings.dashboardConfirmedReservationsHeading),
      findsOneWidget,
    );
    expect(find.text('Јана Трајкова'), findsOneWidget);
    // Confirmed, but the stay is over: the host records how it went.
    expect(find.text('Стефан Ристов'), findsOneWidget);
    expect(find.text(AppStrings.dashboardMarkCompletedButton), findsOneWidget);
    expect(find.text(AppStrings.dashboardMarkNoShowButton), findsOneWidget);
    // Each confirmed booking: a way to message the guest.
    expect(find.text(AppStrings.bookingMessageGuestButton), findsNWidgets(2));
    // The host's own listings: 2 published, 1 under review.
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('rejecting asks for a reason first', (tester) async {
    await _pumpSignedIn(tester, _provider, const ProviderDashboardScreen());
    await tester.tap(find.text(AppStrings.rejectReservationButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.rejectReservationDialogTitle), findsOneWidget);
    final reject = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(
        TextButton,
        AppStrings.rejectReservationButton,
      ),
    );
    // Off until there's a reason.
    expect(tester.widget<TextButton>(reject).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Зафатено');
    await tester.pump();
    expect(tester.widget<TextButton>(reject).onPressed, isNotNull);
    // Backing out sends nothing and keeps the request.
    await tester.tap(find.text(AppStrings.cancelReservationDialogKeep));
    await tester.pumpAndSettle();
    expect(find.text('Ана Петрова'), findsOneWidget);
  });

  testWidgets('My Offers shows the host\'s listings from the backend', (
    tester,
  ) async {
    await _pumpSignedIn(tester, _provider, const ProviderOffersScreen());
    expect(find.text('Куќа кај Ристови'), findsOneWidget);
    expect(find.text('Дегустација на сирење'), findsOneWidget);
    expect(find.text(AppStrings.listingDraftInfo), findsOneWidget);
    // Only the region is known for a backend listing.
    expect(find.text('Пелагониски Регион'), findsWidgets);
    // The backend has no "reactivate".
    await tester.scrollUntilVisible(
      find.text('Стара воденица'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(AppStrings.reactivateListingButton), findsNothing);
    // The sample listings aren't mixed in.
    expect(find.text(AppStrings.listingRejectedReasonPrefix), findsNothing);
  });

  testWidgets('Provider Profile shows the signed-in user', (tester) async {
    await _pumpSignedIn(tester, _provider, const ProviderProfileScreen());
    expect(find.text('Марко Стојанов'), findsWidgets);
  });

  testWidgets('Provider Profile loads from the backend and checks the phone', (
    tester,
  ) async {
    await _pumpSignedIn(tester, _provider, const ProviderProfileScreen());
    // From the fake backend's profile.
    expect(find.text('Куќа Марко'), findsOneWidget);
    expect(find.text('Маврово'), findsOneWidget);
    expect(find.text(AppStrings.providerRejectedBadge), findsOneWidget);
    expect(find.textContaining('Недостасува телефон.'), findsOneWidget);
    // No categories any more: the backend keeps them per listing.
    expect(find.text(AppStrings.providerCategoryHeading), findsNothing);

    final phone = find.widgetWithText(
      TextField,
      AppStrings.registerPhonePlaceholder,
    );
    await tester.enterText(phone, '070 111 222');
    await tester.pump();
    await tester.ensureVisible(find.text(AppStrings.profileSaveButton));
    await tester.tap(find.text(AppStrings.profileSaveButton));
    await tester.pump();
    expect(find.text(AppStrings.providerProfilePhoneInvalid), findsOneWidget);
  });

  testWidgets('deleting the account needs the account email typed first', (
    tester,
  ) async {
    await _pumpSignedIn(tester, _tourist, const SettingsScreen());
    await tester.ensureVisible(
      find.text(AppStrings.settingsDeleteAccountButton),
    );
    await tester.tap(find.text(AppStrings.settingsDeleteAccountButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.settingsDeleteDialogWarning), findsOneWidget);

    TextButton deleteButton() => tester.widget<TextButton>(
      find.ancestor(
        of: find.text(AppStrings.settingsDeleteDialogConfirm),
        matching: find.byType(TextButton),
      ),
    );
    expect(deleteButton().onPressed, isNull);

    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'someone@else.com');
    await tester.pump();
    expect(deleteButton().onPressed, isNull);

    await tester.enterText(fields.first, ' ANA@example.com ');
    await tester.pump();
    expect(deleteButton().onPressed, isNotNull);
  });

  testWidgets('New Ticket needs a long enough title and description', (
    tester,
  ) async {
    await _pumpSignedIn(tester, _tourist, const NewSupportTicketScreen());
    PrimaryButton send() => tester.widget<PrimaryButton>(
      find.widgetWithText(PrimaryButton, AppStrings.newTicketSubmitButton),
    );
    expect(send().onPressed, isNull);
    expect(find.text(AppStrings.newTicketLengthHint), findsNothing);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Ааа');
    await tester.enterText(fields.at(1), 'Кратко');
    await tester.pump();
    expect(find.text(AppStrings.newTicketLengthHint), findsOneWidget);
    expect(send().onPressed, isNull);

    await tester.enterText(fields.at(0), 'Аааа');
    await tester.enterText(fields.at(1), 'Доволно долг опис.');
    await tester.pump();
    expect(find.text(AppStrings.newTicketLengthHint), findsNothing);
    expect(send().onPressed, isNotNull);
  });

  testWidgets('download my data asks first', (tester) async {
    await _pumpSignedIn(tester, _tourist, const SettingsScreen());
    await tester.ensureVisible(
      find.text(AppStrings.settingsDownloadDataButton),
    );
    await tester.tap(find.text(AppStrings.settingsDownloadDataButton));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.settingsExportDialogMessage), findsOneWidget);
    await tester.tap(find.text(AppStrings.cancelReservationDialogKeep));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.settingsExportDialogMessage), findsNothing);
  });
}
