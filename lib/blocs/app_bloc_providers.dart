import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:agroekoturizam/blocs/public_listings/public_listings_bloc.dart';
import 'package:agroekoturizam/blocs/regions/regions_bloc.dart';
import 'package:agroekoturizam/blocs/reservations/reservations_bloc.dart';
import 'package:agroekoturizam/blocs/search/search_bloc.dart';
import 'package:agroekoturizam/blocs/support_tickets/support_tickets_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:bulka_frontend/blocs/amenities/amenities_bloc.dart';
import 'package:bulka_frontend/blocs/auth/auth_bloc.dart';
import 'package:bulka_frontend/blocs/availability/availability_bloc.dart';
import 'package:bulka_frontend/blocs/booking_quote/booking_quote_bloc.dart';
import 'package:bulka_frontend/blocs/categories/categories_bloc.dart';
import 'package:bulka_frontend/blocs/chat/chat_bloc.dart';
import 'package:bulka_frontend/blocs/guest_ratings/guest_ratings_bloc.dart';
import 'package:bulka_frontend/blocs/listing_availability/listing_availability_bloc.dart';
import 'package:bulka_frontend/blocs/listing_reviews/listing_reviews_bloc.dart';
import 'package:bulka_frontend/blocs/listings/listings_bloc.dart';
import 'package:bulka_frontend/blocs/locale/locale_bloc.dart';
import 'package:bulka_frontend/blocs/notification_preferences/notification_preferences_bloc.dart';
import 'package:bulka_frontend/blocs/notifications/notifications_bloc.dart';
import 'package:bulka_frontend/blocs/provider_bookings/provider_bookings_bloc.dart';
import 'package:bulka_frontend/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:bulka_frontend/blocs/public_listings/public_listings_bloc.dart';
import 'package:bulka_frontend/blocs/regions/regions_bloc.dart';
import 'package:bulka_frontend/blocs/reservations/reservations_bloc.dart';
import 'package:bulka_frontend/blocs/search/search_bloc.dart';
import 'package:bulka_frontend/blocs/support_tickets/support_tickets_bloc.dart';
import 'package:bulka_frontend/core/network/api_client.dart';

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
        BlocProvider(create: (_) => NotificationsBloc()),
        BlocProvider(create: (_) => NotificationPreferencesBloc()),
        BlocProvider(create: (_) => ProviderBookingsBloc()),
        BlocProvider(create: (_) => ProviderListingsBloc()),
        BlocProvider(create: (_) => SupportTicketsBloc()),
      ],
      child: child,
    );
  }
}
