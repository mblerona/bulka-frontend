import 'package:flutter/material.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/models/listing_amenity.dart';
import 'package:agroekoturizam/models/listing_category.dart';
import 'package:agroekoturizam/models/public_listing.dart' show resolveMediaUrl;

/// A provider's listing lifecycle state. [label]/[badgeBackground]/
/// [badgeTextColor] centralize the Figma status styling here instead of
/// scattering raw status strings or color-picking logic across the
/// widgets that render a listing — same convention as `TicketStatus`/
/// `ReservationStatus`.
enum ListingStatus {
  active,
  pendingReview,
  rejected,

  /// Not sent for review yet (a backend `Draft`). Not in the Figma design;
  /// shown under "Сите" only.
  draft,
  archived;

  /// A host's listing from `/api/provider/itemized-listings/page`, by the
  /// website's rules (`s`/`o` in `itemizedListingUi-*.js`): a `Draft` or
  /// `Unpublished` listing with `submittedForApprovalAtUtc` is waiting for
  /// review; a `Draft` with a `rejectionReason` was sent back by the
  /// moderator. `Unpublished`, `Suspended` and `Archived` are all shown as
  /// archived (the app has no separate states for them).
  static ListingStatus fromApi(
    String? status, {
    required bool submitted,
    String? rejectionReason,
  }) {
    final s = (status ?? '').toLowerCase();
    if (s == 'published') return ListingStatus.active;
    final notLive = s == 'draft' || s == 'unpublished';
    if (notLive && submitted) return ListingStatus.pendingReview;
    if (s == 'draft') {
      return (rejectionReason ?? '').trim().isNotEmpty
          ? ListingStatus.rejected
          : ListingStatus.draft;
    }
    return ListingStatus.archived;
  }

  String get label {
    switch (this) {
      case ListingStatus.active:
        return AppStrings.listingStatusActive;
      case ListingStatus.pendingReview:
        return AppStrings.listingStatusPendingReview;
      case ListingStatus.rejected:
        return AppStrings.listingStatusRejected;
      case ListingStatus.draft:
        return AppStrings.listingStatusDraft;
      case ListingStatus.archived:
        return AppStrings.listingStatusArchived;
    }
  }

  Color get badgeBackground {
    switch (this) {
      case ListingStatus.active:
        return AppColors.profileSoftMint;
      case ListingStatus.pendingReview:
        return AppColors.listingPendingReviewBadgeBackground;
      case ListingStatus.rejected:
        return AppColors.listingRejectedBadgeBackground;
      case ListingStatus.draft:
      case ListingStatus.archived:
        return AppColors.profileStatCardBorder;
    }
  }

  Color get badgeTextColor {
    switch (this) {
      case ListingStatus.active:
        return AppColors.agroInk500;
      case ListingStatus.pendingReview:
        return AppColors.dashboardPendingReviewAccent;
      case ListingStatus.rejected:
        return AppColors.settingsDangerColor;
      case ListingStatus.draft:
      case ListingStatus.archived:
        return AppColors.profileSecondaryText;
    }
  }
}

/// A provider's listing/offer.
///
/// `reservationCount`/`rating` only matter for `active` listings,
/// `rejectionReason` only for `rejected` ones; `updatedAt` doubles as
/// "time of last status change" for the pending-review and archived
/// cards' derived messages, so there's no separate `archivedAt`/
/// `createdAt`.
///
/// `category`/`description`/`price`/`guestCapacity`/`roomCount`/
/// `bedCount`/`amenities`/`photoPaths` were added alongside the Create
/// Offer wizard — they're real data the wizard collects and a listing
/// needs to represent, not speculative fields. `photoPaths` are local
/// file-system paths only (no upload yet); easy to swap for remote URLs
/// once real media upload exists.
///
/// `hostSinceYear` — added for the Buyer Listing Details screen's host
/// row ("Тука од 2021"). There's no provider-account model anywhere in
/// this app yet (a listing has no relation back to a provider's profile
/// at all), so this is deliberately nullable and NOT collected by the
/// Create Offer wizard — a freshly published listing has no host-tenure
/// data to show yet, which is honest; only the mock seed data below sets
/// it, standing in for what a real provider-account "joined" date would
/// eventually supply.
class ProviderListing {
  const ProviderListing({
    required this.id,
    required this.title,
    required this.status,
    required this.location,
    required this.updatedAt,
    this.reservationCount = 0,
    this.rating,
    this.rejectionReason,
    this.category,
    this.description = '',
    this.price = 0,
    this.guestCapacity = 0,
    this.roomCount = 0,
    this.bedCount = 0,
    this.amenities = const {},
    this.photoPaths = const [],
    this.imageUrl,
    this.hostSinceYear,
    this.regionId,
    this.isFromBackend = false,
  });

  /// One of the signed-in host's listings from
  /// `GET /api/provider/itemized-listings/page`
  /// (`ProviderItemizedListingSummaryDto`). Null without an id. The summary
  /// has no place name, only [regionId] (the screen names the region), and
  /// no price or capacity.
  static ProviderListing? fromProviderSummaryJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    DateTime? time(Object? value) =>
        value is String ? DateTime.tryParse(value)?.toLocal() : null;
    final submitted = time(json['submittedForApprovalAtUtc']);
    final rejectionReason = (json['rejectionReason'] as String?)?.trim();
    return ProviderListing(
      id: id,
      title: (json['title'] as String?)?.trim() ?? '',
      status: ListingStatus.fromApi(
        json['status'] as String?,
        submitted: submitted != null,
        rejectionReason: rejectionReason,
      ),
      location: '',
      regionId: json['regionId'] as String?,
      // When it was sent for review, else when it was made: the summary has
      // no "last changed" time.
      updatedAt: submitted ?? time(json['createdAtUtc']) ?? DateTime.now(),
      rejectionReason: rejectionReason == null || rejectionReason.isEmpty
          ? null
          : rejectionReason,
      description: (json['shortDescription'] as String?)?.trim() ?? '',
      imageUrl: resolveMediaUrl(json['coverImageUrl'] as String?),
      isFromBackend: true,
    );
  }

  final String id;
  final String title;
  final ListingStatus status;
  final String location;
  final DateTime updatedAt;
  final int reservationCount;
  final double? rating;
  final String? rejectionReason;

  /// Null for listings without a category.
  final ListingCategory? category;
  final String description;
  final double price;
  final int guestCapacity;
  final int roomCount;
  final int bedCount;
  final Set<ListingAmenity> amenities;
  final List<String> photoPaths;

  /// A backend listing's photo (its cover image); null for listings made
  /// on this device, which use [photoPaths].
  final String? imageUrl;
  final int? hostSinceYear;

  /// A backend listing's region (`Region.id`), shown when [location] is
  /// empty.
  final String? regionId;

  /// One of the signed-in host's listings from the backend, not made on
  /// this device.
  final bool isFromBackend;

  ProviderListing copyWith({
    ListingStatus? status,
    DateTime? updatedAt,
    String? rejectionReason,
  }) {
    return ProviderListing(
      id: id,
      title: title,
      status: status ?? this.status,
      location: location,
      updatedAt: updatedAt ?? this.updatedAt,
      reservationCount: reservationCount,
      rating: rating,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      category: category,
      description: description,
      price: price,
      guestCapacity: guestCapacity,
      roomCount: roomCount,
      bedCount: bedCount,
      amenities: amenities,
      photoPaths: photoPaths,
      imageUrl: imageUrl,
      hostSinceYear: hostSinceYear,
      regionId: regionId,
      isFromBackend: isFromBackend,
    );
  }
}
