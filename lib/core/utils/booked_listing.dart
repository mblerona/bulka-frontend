import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bulka_frontend/blocs/listings/listings_bloc.dart';
import 'package:bulka_frontend/blocs/public_listings/public_listings_bloc.dart';
import 'package:bulka_frontend/models/provider_listing.dart';
import 'package:bulka_frontend/models/reservation.dart';

/// A reservation's listing: one of the sample listings, or a backend
/// listing the Tourist booked (see `PublicListing.toBookingListing`).
/// Reservations are still local, so they point at either.
ProviderListing? findBookedListing(BuildContext context, String listingId) {
  return context.read<ListingsBloc>().state.byId(listingId) ??
      context
          .read<PublicListingsBloc>()
          .state
          .byId(listingId)
          ?.toBookingListing();
}

/// [reservation]'s listing for its card and details: [findBookedListing],
/// or, for a backend booking whose listing isn't loaded with its items, one
/// made from what the booking itself says (title and address), with the
/// listing's photo if it's in the listings list.
ProviderListing? listingForReservation(
  BuildContext context,
  Reservation reservation,
) {
  final listingId = reservation.listingId;
  final found = listingId == null
      ? null
      : findBookedListing(context, listingId);
  if (found != null || !reservation.isFromBackend) return found;
  final listed = listingId == null
      ? null
      : context.read<PublicListingsBloc>().state.byId(listingId);
  return ProviderListing(
    id: listingId ?? reservation.id,
    title: reservation.listingName,
    status: ListingStatus.active,
    location: reservation.listingLocation!,
    updatedAt: reservation.updatedAt,
    imageUrl:
        listed?.coverImageUrl ??
        (listed == null || listed.imageUrls.isEmpty
            ? null
            : listed.imageUrls.first),
  );
}
