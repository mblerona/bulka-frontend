part of 'provider_listing_counts_bloc.dart';

sealed class ProviderListingCountsEvent {
  const ProviderListingCountsEvent();
}

/// Counts the listings of the Provider with account id [userId], each time
/// the Dashboard opens.
final class ProviderListingCountsRequested extends ProviderListingCountsEvent {
  const ProviderListingCountsRequested(this.userId);

  final String userId;
}
