import 'package:flutter_test/flutter_test.dart';
import 'package:bulka_frontend/blocs/provider_listing_counts/provider_listing_counts_bloc.dart';

void main() {
  test('published listings are active', () {
    expect(ProviderListingCountsBloc.isActive('Published'), isTrue);
    expect(ProviderListingCountsBloc.isActive('Draft'), isFalse);
    expect(ProviderListingCountsBloc.isActive('Unpublished'), isFalse);
  });

  test('listings waiting for a moderator are under review', () {
    expect(
      ProviderListingCountsBloc.isUnderReview('PendingModeration'),
      isTrue,
    );
    expect(ProviderListingCountsBloc.isUnderReview('InReview'), isTrue);
    expect(ProviderListingCountsBloc.isUnderReview('Published'), isFalse);
    expect(ProviderListingCountsBloc.isUnderReview('Draft'), isFalse);
  });

  test('counts belong to one account', () {
    const state = ProviderListingCountsState(
      countedFor: 'host',
      active: 2,
      underReview: 1,
    );
    expect(state.forProvider('host'), (2, 1));
    expect(state.forProvider('other'), (null, null));
  });
}
