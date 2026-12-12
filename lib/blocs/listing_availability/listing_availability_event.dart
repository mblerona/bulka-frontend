part of 'listing_availability_bloc.dart';

sealed class ListingAvailabilityEvent {
  const ListingAvailabilityEvent();
}

/// Booking Request opened for the listing [slug].
final class ListingAvailabilityRequested extends ListingAvailabilityEvent {
  const ListingAvailabilityRequested(this.slug);

  final String slug;
}
