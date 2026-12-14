part of 'provider_listings_bloc.dart';

sealed class ProviderListingsEvent {
  const ProviderListingsEvent();
}

/// Loads the listings of the Provider with account id [userId], each time
/// the Dashboard, My Offers or the Provider profile opens.
final class ProviderListingsRequested extends ProviderListingsEvent {
  const ProviderListingsRequested(this.userId);

  final String userId;
}
