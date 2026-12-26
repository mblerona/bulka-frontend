import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/listings/listings_bloc.dart';
import 'package:agroekoturizam/blocs/listing_reviews/listing_reviews_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/blocs/provider_bookings/provider_bookings_bloc.dart';
import 'package:agroekoturizam/blocs/provider_listings/provider_listings_bloc.dart';
import 'package:agroekoturizam/blocs/regions/regions_bloc.dart';
import 'package:agroekoturizam/models/reservation.dart';
import 'package:agroekoturizam/widgets/load_failed_message.dart';
import 'package:agroekoturizam/widgets/provider_listing_photo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/utils/ago_label.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';
import 'package:agroekoturizam/widgets/status_badge.dart';

class _FilterOption {
  const _FilterOption(this.label, this.status);
  final String label;
  final ListingStatus? status;
}

List<_FilterOption> get _filters => [
  _FilterOption(AppStrings.offersFilterAll, null),
  _FilterOption(AppStrings.offersFilterActive, ListingStatus.active),
  _FilterOption(
    AppStrings.offersFilterPendingReview,
    ListingStatus.pendingReview,
  ),
  _FilterOption(AppStrings.offersFilterRejected, ListingStatus.rejected),
];

class ProviderOffersScreen extends StatefulWidget {
  const ProviderOffersScreen({super.key});

  @override
  State<ProviderOffersScreen> createState() => _ProviderOffersScreenState();
}

/// "Моите понуди". For a signed-in host: their listings from the backend
/// ([ProviderListingsBloc]), loaded on every visit, plus any made with the
/// Create Offer wizard on this device (which doesn't reach the backend
/// yet). Without a signed-in user (tests, the screen catalog): the sample
/// listings.
class _ProviderOffersScreenState extends State<ProviderOffersScreen> {
  // null == "Сите" (all) — local UI state, since only this screen cares
  // which filter is currently selected.
  ListingStatus? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final userId = context.read<AuthBloc>().state.user?.id;
    if (userId == null) return;
    context.read<ProviderListingsBloc>().add(ProviderListingsRequested(userId));
    // For each listing's bookings this month.
    context.read<ProviderBookingsBloc>().add(ProviderBookingsRequested(userId));
    // Backend listings only have their region's id.
    final language = context.read<LocaleBloc>().state.locale.languageCode;
    final regions = context.read<RegionsBloc>();
    if (regions.state.needsLoadFor(language)) {
      regions.add(RegionsRequested(language));
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.select((AuthBloc bloc) => bloc.state.user?.id);
    final local = context.watch<ListingsBloc>().state;
    final remote = context.watch<ProviderListingsBloc>().state;
    final all = userId == null
        ? local.listings
        : [...local.created, ...remote.forProvider(userId)];
    final listings = _selectedFilter == null
        ? all
        : all.where((l) => l.status == _selectedFilter).toList();
    final loading =
        userId != null &&
        !remote.hasLoaded &&
        remote.status != ProviderListingsStatus.failed;
    final failed =
        userId != null && remote.status == ProviderListingsStatus.failed;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ScreenHeader(
            showActions: true,
            title: AppStrings.offersTitle,
            subtitle: AppStrings.offersSubtitle,
            titleFontSize: AppDimensions.dsHeaderSubtitleTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsRootHeaderGap,
            subtitleFontSize: AppDimensions.dsSubheadingFontSize,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: AppDimensions.dsBodyHorizontalPadding,
                  right: AppDimensions.dsBodyHorizontalPadding,
                  top: AppDimensions.dsRootBodyTopPadding,
                  bottom: AppDimensions.profileBodyBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PrimaryButton(
                      label: AppStrings.dashboardAddListingButton,
                      backgroundColor: AppColors.actionPrimary,
                      // The wizard lives under the Dashboard tab.
                      onPressed: () => context.go(AppRoutes.newOffer),
                    ),
                    const SizedBox(height: AppDimensions.offersBodyGap),
                    _FilterChipRow(
                      selected: _selectedFilter,
                      onSelected: (status) {
                        setState(() => _selectedFilter = status);
                      },
                    ),
                    const SizedBox(height: AppDimensions.offersBodyGap),
                    if (failed) ...[
                      LoadFailedMessage(
                        message: AppStrings.listingsLoadFailed,
                        onRetry: _load,
                      ),
                      const SizedBox(height: AppDimensions.offersBodyGap),
                    ],
                    if (loading && listings.isEmpty)
                      const Center(child: CircularProgressIndicator())
                    else if (all.isEmpty && !failed)
                      Text(
                        AppStrings.offersEmpty,
                        style: const TextStyle(
                          fontSize: AppDimensions.dsInputFontSize,
                          color: AppColors.profileSecondaryText,
                        ),
                      ),
                    for (var i = 0; i < listings.length; i++) ...[
                      _ListingCard(
                        listing: listings[i],
                        // Only listings made on this device: the backend
                        // has no "reactivate" (the website has none either).
                        onReactivate: listings[i].isFromBackend
                            ? null
                            : () => context.read<ListingsBloc>().add(
                                ListingReactivated(listings[i].id),
                              ),
                      ),
                      if (i != listings.length - 1)
                        const SizedBox(height: AppDimensions.offersBodyGap),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow({required this.selected, required this.onSelected});

  final ListingStatus? selected;
  final ValueChanged<ListingStatus?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < _filters.length; i++) ...[
            _FilterChip(
              label: _filters[i].label,
              isSelected: _filters[i].status == selected,
              onTap: () => onSelected(_filters[i].status),
            ),
            if (i != _filters.length - 1)
              const SizedBox(width: AppDimensions.offersFilterChipGap),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.offersFilterChipHorizontalPadding,
          vertical: AppDimensions.offersFilterChipVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.agroForest950 : AppColors.white,
          border: isSelected
              ? null
              : Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.pillBorderRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            fontSize: AppDimensions.offersFilterChipFontSize,
            color: isSelected
                ? AppColors.white
                : AppColors.profileSecondaryText,
          ),
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing, required this.onReactivate});

  final ProviderListing listing;

  /// Null hides "Активирај повторно" (backend listings).
  final VoidCallback? onReactivate;

  /// A backend listing: the host's bookings of it starting this month
  /// (as the Dashboard counts them). Others: their stored count.
  int _reservationsThisMonth(BuildContext context) {
    if (!listing.isFromBackend) return listing.reservationCount;
    final userId = context.select((AuthBloc bloc) => bloc.state.user?.id);
    final now = DateTime.now();
    return context
        .watch<ProviderBookingsBloc>()
        .state
        .forProvider(userId)
        .where(
          (b) =>
              b.listingId == listing.id &&
              b.startDate.year == now.year &&
              b.startDate.month == now.month &&
              (b.status == ReservationStatus.pending ||
                  b.status == ReservationStatus.accepted ||
                  b.status == ReservationStatus.completed),
        )
        .length;
  }

  /// A backend listing has only its region.
  String _location(BuildContext context) {
    if (listing.location.isNotEmpty) return listing.location;
    return context.select(
      (RegionsBloc bloc) => bloc.state.byId(listing.regionId)?.name ?? '',
    );
  }

  /// Call from `build`: it subscribes to the reviews and bookings.
  String? _infoLine(BuildContext context) {
    switch (listing.status) {
      case ListingStatus.active:
        final rating = context
            .watch<ListingReviewsBloc>()
            .state
            .effectiveRating(listing);
        final ratingText = rating != null
            ? ' · ${rating.toStringAsFixed(1)} ★'
            : '';
        return '${_reservationsThisMonth(context)} '
            '${AppStrings.listingReservationsThisMonthLabel}$ratingText';
      case ListingStatus.pendingReview:
        return '${AppStrings.listingSubmittedForReviewLabel} '
            '${agoLabel(listing.updatedAt)}.';
      case ListingStatus.rejected:
        return '${AppStrings.listingRejectedReasonPrefix}'
            '${listing.rejectionReason ?? ''}';
      case ListingStatus.draft:
        return AppStrings.listingDraftInfo;
      case ListingStatus.archived:
        // The summary has no archive date for a backend listing.
        if (listing.isFromBackend) return null;
        return '${AppStrings.listingArchivedOnLabel} '
            '${_formatDate(listing.updatedAt)}.';
    }
  }

  Widget? _buildAction() {
    switch (listing.status) {
      case ListingStatus.active:
        return _OfferActionButton(
          label: AppStrings.editListingButton,
          // TODO: navigate to an Edit Listing screen once one exists.
          onTap: () {},
        );
      case ListingStatus.pendingReview:
      case ListingStatus.draft:
        return null;
      case ListingStatus.rejected:
        return _OfferActionButton(
          label: AppStrings.editAndResubmitListingButton,
          // TODO: navigate to an Edit Listing screen once one exists —
          // resubmission should happen after a successful edit there.
          onTap: () {},
        );
      case ListingStatus.archived:
        final reactivate = onReactivate;
        if (reactivate == null) return null;
        return _OfferActionButton(
          label: AppStrings.reactivateListingButton,
          onTap: reactivate,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = _buildAction();
    final infoLine = _infoLine(context);
    final location = _location(context);
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.profileStatCardBackground,
        border: Border.all(color: AppColors.profileStatCardBorder),
        borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProviderListingPhoto(
            listing: listing,
            width: double.infinity,
            height: AppDimensions.offersCardImageHeight,
            placeholderColor: AppColors.profileSoftMint,
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.offersCardInfoPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        listing.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppDimensions.offersCardTitleFontSize,
                          color: AppColors.agroForest950,
                        ),
                      ),
                    ),
                    StatusBadge(
                      label: listing.status.label,
                      backgroundColor: listing.status.badgeBackground,
                      textColor: listing.status.badgeTextColor,
                      horizontalPadding:
                          AppDimensions.dsStatusPillHorizontalPadding,
                      verticalPadding:
                          AppDimensions.dsStatusPillVerticalPadding,
                      fontSize: AppDimensions.dsStatusPillFontSize,
                    ),
                  ],
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.offersCardInfoGap),
                  Text(
                    location,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: AppDimensions.offersCardMetaFontSize,
                      color: AppColors.profileSecondaryText,
                    ),
                  ),
                ],
                if (infoLine != null) ...[
                  const SizedBox(height: AppDimensions.offersCardInfoGap),
                  Text(
                    infoLine,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: AppDimensions.offersCardMetaFontSize,
                      color: AppColors.profileSecondaryText,
                    ),
                  ),
                ],
                if (action != null) ...[
                  const SizedBox(height: AppDimensions.offersCardInfoGap),
                  SizedBox(width: double.infinity, child: action),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferActionButton extends StatelessWidget {
  const _OfferActionButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.dashboardActionButtonVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(
            AppDimensions.dashboardActionButtonRadius,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: AppDimensions.dashboardActionButtonFontSize,
            color: AppColors.agroInk500,
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}
