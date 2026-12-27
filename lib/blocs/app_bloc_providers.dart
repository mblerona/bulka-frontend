import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/blocs/account/account_bloc.dart';
import 'package:agroekoturizam/blocs/amenities/amenities_bloc.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/availability/availability_bloc.dart';
import 'package:agroekoturizam/blocs/booking_quote/booking_quote_bloc.dart';
import 'package:agroekoturizam/blocs/categories/categories_bloc.dart';
import 'package:agroekoturizam/blocs/chat/chat_bloc.dart';
import 'package:agroekoturizam/blocs/favorites/favorites_bloc.dart';
import 'package:agroekoturizam/blocs/guest_ratings/guest_ratings_bloc.dart';
import 'package:agroekoturizam/blocs/listing_availability/listing_availability_bloc.dart';
import 'package:agroekoturizam/blocs/listing_reviews/listing_reviews_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/blocs/notification_preferences/notification_preferences_bloc.dart';
import 'package:agroekoturizam/blocs/notifications/notifications_bloc.dart';
import 'package:agroekoturizam/blocs/provider_bookings/provider_bookings_bloc.dart';
import 'package:agroekoturizam/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:agroekoturizam/blocs/create_offer/create_offer_bloc.dart';
import 'package:agroekoturizam/blocs/provider_calendar/provider_calendar_bloc.dart';
import 'package:agroekoturizam/blocs/provider_profile/provider_profile_bloc.dart';
import 'package:agroekoturizam/blocs/public_listings/public_listings_bloc.dart';
import 'package:agroekoturizam/blocs/regions/regions_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/blocs/search/search_bloc.dart';
import 'package:agroekoturizam/blocs/support_tickets/support_tickets_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';

/// Creates every app-wide bloc, once, above the router — so every screen
/// and route builder can `context.read`/`context.watch` them. Each
/// `AgroEkoTurizamApp` (and each test) gets fresh blocs.
class AppBlocProviders extends StatelessWidget {
  const AppBlocProviders({
    super.key,
    required this.initialLocale,
    required this.child,
  });

  /// From [LocaleBloc.loadInitialLocale].
  final Locale initialLocale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LocaleBloc(initialLocale: initialLocale)),
        BlocProvider(
          // Created right away so the API client can report an expired
          // session even before any screen has read it.
          lazy: false,
          create: (_) {
            final bloc = AuthBloc();
            ApiClient.instance.onSessionExpired = () =>
                bloc.add(const AuthSessionExpired());
            return bloc;
          },
        ),
        BlocProvider(create: (_) => CategoriesBloc()),
        BlocProvider(create: (_) => AmenitiesBloc()),
        BlocProvider(create: (_) => RegionsBloc()),
        BlocProvider(create: (_) => PublicListingsBloc()),
        BlocProvider(create: (_) => ListingsBloc()),
        BlocProvider(create: (_) => ReservationsBloc()),
        BlocProvider(create: (_) => BookingQuoteBloc()),
        BlocProvider(create: (_) => ListingReviewsBloc()),
        BlocProvider(create: (_) => GuestRatingsBloc()),
        BlocProvider(create: (_) => AvailabilityBloc()),
        BlocProvider(create: (_) => ListingAvailabilityBloc()),
        BlocProvider(create: (_) => SearchBloc()),
        BlocProvider(create: (_) => ChatBloc()),
        BlocProvider(create: (_) => FavoritesBloc()),
        BlocProvider(create: (_) => NotificationsBloc()),
        BlocProvider(create: (_) => NotificationPreferencesBloc()),
        BlocProvider(create: (_) => AccountBloc()),
        BlocProvider(create: (_) => ProviderBookingsBloc()),
        BlocProvider(create: (_) => ProviderListingsBloc()),
        BlocProvider(create: (_) => ProviderProfileBloc()),
        BlocProvider(create: (_) => ProviderCalendarBloc()),
        BlocProvider(create: (_) => CreateOfferBloc()),
        BlocProvider(create: (_) => SupportTicketsBloc()),
      ],
      child: _PreferredLanguageSync(child: child),
    );
  }
}

/// Keeps the backend's language for the signed-in user in step with the
/// app's, like the website does: when the language changes, and when
/// someone signs in. AuthBloc skips it when nothing needs saving.
class _PreferredLanguageSync extends StatelessWidget {
  const _PreferredLanguageSync({required this.child});

  final Widget child;

  void _sync(BuildContext context) {
    final code = context.read<LocaleBloc>().state.locale.languageCode;
    context.read<AuthBloc>().add(AuthPreferredLanguageChanged(code));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocaleBloc, LocaleState>(
          listenWhen: (before, now) => before.locale != now.locale,
          listener: (context, _) => _sync(context),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (before, now) =>
              now.user != null && before.user?.id != now.user?.id,
          listener: (context, _) => _sync(context),
        ),
      ],
      child: child,
    );
  }
}
