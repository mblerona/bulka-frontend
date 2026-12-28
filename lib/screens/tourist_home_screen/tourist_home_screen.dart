import 'dart:math';

import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/auth/auth_bloc.dart';
import 'package:agroekoturizam/blocs/banners/banners_bloc.dart';
import 'package:agroekoturizam/blocs/categories/categories_bloc.dart';
import 'package:agroekoturizam/blocs/locale/locale_bloc.dart';
import 'package:agroekoturizam/blocs/public_listings/public_listings_bloc.dart';
import 'package:agroekoturizam/blocs/search/search_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/routing/app_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/utils/listing_format.dart';
import 'package:agroekoturizam/models/home_category.dart';
import 'package:agroekoturizam/models/listing_search_filter.dart';
import 'package:agroekoturizam/models/promo_banner.dart';
import 'package:agroekoturizam/models/public_listing.dart';
import 'package:agroekoturizam/models/registration_profile.dart';
import 'package:agroekoturizam/screens/tourist_home_screen/search_filters_sheet.dart';
import 'package:agroekoturizam/widgets/header_actions.dart';
import 'package:agroekoturizam/widgets/listing_image.dart';
import 'package:agroekoturizam/widgets/load_failed_message.dart';

/// Buyer/Tourist "Дома" — the Figma "20 – Buyer · Discover Home" frame.
/// Categories and the recommended (newest) listings come from the backend
/// (`CategoriesBloc`, `PublicListingsBloc`). The search bar opens the
/// filter sheet and a category chip searches that category (→ Search
/// Results); each listing card opens Listing Details.
class TouristHomeScreen extends StatefulWidget {
  const TouristHomeScreen({super.key, this.profile});

  /// Null shows the signed-in user (or the sample guest when nobody is
  /// signed in, e.g. in tests).
  final RegistrationProfile? profile;

  static const RegistrationProfile _sampleProfile = RegistrationProfile(
    fullName: 'Јована Јованова',
    email: 'jovana@example.com',
    phone: '070 123 456',
  );

  @override
  State<TouristHomeScreen> createState() => _TouristHomeScreenState();
}

class _TouristHomeScreenState extends State<TouristHomeScreen> {
  @override
  void initState() {
    super.initState();
    _loadHomeData(context);
  }

  Future<void> _openFilters() async {
    final search = context.read<SearchBloc>();
    final result = await showModalBottomSheet<ListingSearchFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.filtersSheetRadius),
        ),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      builder: (_) => SearchFiltersSheet(initialFilter: search.state.filter),
    );
    if (result == null || !mounted) return;
    search.add(SearchFilterApplied(result));
    context.go(AppRoutes.search);
  }

  String _firstNameOf(RegistrationProfile profile) {
    final trimmed = profile.fullName.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc bloc) => bloc.state.user);
    final profile =
        widget.profile ??
        (user != null
            ? RegistrationProfile.fromAuthUser(user)
            : TouristHomeScreen._sampleProfile);

    // Categories and listings come translated from the backend, so reload
    // them in the new language.
    return BlocListener<LocaleBloc, LocaleState>(
      listenWhen: (previous, current) => previous.locale != current.locale,
      listener: (context, _) => _loadHomeData(context),
      child: _buildScreen(profile),
    );
  }

  Widget _buildScreen(RegistrationProfile profile) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          _HomeHeader(greetingName: _firstNameOf(profile)),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppDimensions.dsRootBodyTopPadding,
                  bottom: AppDimensions.profileBodyBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.dsBodyHorizontalPadding,
                      ),
                      child: _SearchBar(onTap: _openFilters),
                    ),
                    const _BannerRow(),
                    const SizedBox(height: AppDimensions.homeBodyGap),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.dsBodyHorizontalPadding,
                      ),
                      child: _sectionHeading(AppStrings.homeCategoriesHeading),
                    ),
                    const SizedBox(height: AppDimensions.dashboardSectionGap),
                    const _CategoryRow(),
                    const SizedBox(height: AppDimensions.homeBodyGap),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.dsBodyHorizontalPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeading(AppStrings.homeRecommendedHeading),
                          const SizedBox(
                            height: AppDimensions.dashboardSectionGap,
                          ),
                          const _RecommendedListings(),
                        ],
                      ),
                    ),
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

/// Loads Home's categories and recommended listings in the current
/// language unless they're already loaded (or loading) in it.
void _loadHomeData(BuildContext context) {
  final language = context.read<LocaleBloc>().state.locale.languageCode;
  final categories = context.read<CategoriesBloc>();
  if (categories.state.needsLoadFor(language)) {
    categories.add(CategoriesRequested(language));
  }
  final listings = context.read<PublicListingsBloc>();
  if (listings.state.needsRecommendedFor(language)) {
    listings.add(RecommendedListingsRequested(language));
  }
  final banners = context.read<BannersBloc>();
  if (banners.state.needsLoadFor(language)) {
    banners.add(BannersRequested(language));
  }
}

/// Searches [category] and opens Search Results.
void _searchCategory(BuildContext context, HomeCategory category) {
  context.read<SearchBloc>().add(
    SearchFilterApplied(ListingSearchFilter()..categoryId = category.id),
  );
  context.go(AppRoutes.search);
}

class _RecommendedListings extends StatelessWidget {
  const _RecommendedListings();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PublicListingsBloc>().state;
    final listings = state.recommended;
    if (listings.isEmpty) {
      return switch (state.recommendedStatus) {
        ListingsLoadStatus.failed => LoadFailedMessage(
          message: AppStrings.listingsLoadFailed,
          onRetry: () => _loadHomeData(context),
        ),
        ListingsLoadStatus.loaded => const SizedBox.shrink(),
        _ => const Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppDimensions.homeCategoryCardVerticalPadding,
          ),
          child: SectionLoadingIndicator(),
        ),
      };
    }
    return Column(
      children: [
        for (var i = 0; i < listings.length; i++) ...[
          _ListingCard(listing: listings[i]),
          if (i != listings.length - 1)
            const SizedBox(height: AppDimensions.homeListingCardGap),
        ],
      ],
    );
  }
}

Widget _sectionHeading(String label) {
  return Text(
    label,
    style: const TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: AppDimensions.homeSectionHeadingFontSize,
      color: AppColors.agroForest950,
    ),
  );
}

/// Dark green Header Band — logo + greeting + subtitle, no back button
/// (unlike `ScreenHeader`, which always renders one; this frame's Figma
/// header has none, so a dedicated header is used here instead of forcing
/// `ScreenHeader` to fit).
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.greetingName});

  final String greetingName;

  @override
  Widget build(BuildContext context) {
    // The actions row takes the space above the title that the top padding
    // already leaves; it only pushes the title down when the status bar
    // needs more of that space.
    const actionsHeight =
        AppDimensions.headerActionSize + AppDimensions.headerActionsBottomGap;
    final top = max(
      AppDimensions.dsHeaderTopPadding - actionsHeight,
      MediaQuery.paddingOf(context).top + AppDimensions.headerActionsTopGap,
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        left: AppDimensions.dsHeaderHorizontalPadding,
        right: AppDimensions.dsHeaderHorizontalPadding,
        top: top,
        bottom: AppDimensions.dsCompactHeaderBottomPadding,
      ),
      decoration: const BoxDecoration(
        color: AppColors.agroForest950,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppDimensions.dsRadiusSm),
          bottomRight: Radius.circular(AppDimensions.dsRadiusSm),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(alignment: Alignment.centerRight, child: HeaderActions()),
          const SizedBox(height: AppDimensions.headerActionsBottomGap),
          Row(
            children: [
              SizedBox(
                width: AppDimensions.dsHeaderLogoSize,
                height: AppDimensions.dsHeaderLogoSize,
                child: Stack(
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Positioned(
                      left: AppDimensions.dsHeaderLogoMarkOffset,
                      top: AppDimensions.dsHeaderLogoMarkOffset,
                      width: AppDimensions.dsHeaderLogoMarkSize,
                      height: AppDimensions.dsHeaderLogoMarkSize,
                      child: Image.asset(
                        'assets/images/SplashScreen/logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.dsHeaderTitleRowGap),
              Expanded(
                child: Text(
                  '${AppStrings.homeGreetingPrefix}$greetingName '
                  '${AppStrings.homeGreetingEmoji}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: AppDimensions.homeHeaderGreetingFontSize,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.dsRootHeaderGap),
          Text(
            AppStrings.homeSubtitle,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dsSubheadingFontSize,
              color: AppColors.languageLabelText,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.homeSearchHorizontalPadding,
          vertical: AppDimensions.homeSearchVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.profileStatCardBackground,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.pillBorderRadius),
        ),
        child: Row(
          children: [
            const Text(
              AppStrings.homeSearchIconGlyph,
              style: TextStyle(fontSize: AppDimensions.homeSearchIconFontSize),
            ),
            const SizedBox(width: AppDimensions.homeSearchGap),
            Expanded(
              child: Text(
                AppStrings.homeSearchPlaceholder,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: AppDimensions.homeSearchFontSize,
                  color: AppColors.profileSecondaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The promo banners from `GET /api/banners` ([BannersBloc]), scrolling
/// sideways. Hidden (with its gap) while there are none: loading, failed,
/// or no banners running.
class _BannerRow extends StatelessWidget {
  const _BannerRow();

  // Figma's banner colors, in turn, behind banners without a picture.
  static const _colors = [
    AppColors.homeBannerGold,
    AppColors.agroInk500,
    AppColors.agroGreen700,
  ];

  @override
  Widget build(BuildContext context) {
    final banners = context.watch<BannersBloc>().state.banners;
    if (banners.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.homeBodyGap),
      child: SizedBox(
        height: AppDimensions.homeBannerHeight,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(
            left: AppDimensions.dsBodyHorizontalPadding,
            right: AppDimensions.dsBodyHorizontalPadding,
          ),
          itemCount: banners.length,
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.only(
              right: index == banners.length - 1
                  ? 0
                  : AppDimensions.homeBannerGap,
            ),
            child: _BannerCard(
              banner: banners[index],
              color: _colors[index % _colors.length],
            ),
          ),
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.color});

  final PromoBanner banner;
  final Color color;

  void _open(BuildContext context) {
    context.read<BannersBloc>().add(BannerClicked(banner.id));
    final target = banner.target;
    final slug = target.listingSlug;
    if (slug != null) {
      context.push(AppRoutes.listing(context, slug));
      return;
    }
    if (target.regionId != null || target.categoryId != null) {
      context.read<SearchBloc>().add(
        SearchFilterApplied(
          ListingSearchFilter()
            ..regionId = target.regionId
            ..categoryId = target.categoryId,
        ),
      );
    }
    context.go(AppRoutes.search);
  }

  @override
  Widget build(BuildContext context) {
    final image = banner.imageUrl;
    final action = banner.ctaLabel;
    return GestureDetector(
      onTap: () => _open(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.homeBannerRadius),
        child: Container(
          width: AppDimensions.homeBannerWidth,
          color: color,
          child: Stack(
            children: [
              if (image != null) ...[
                Positioned.fill(
                  child: ListingImage(
                    url: image,
                    height: AppDimensions.homeBannerHeight,
                  ),
                ),
                // Keeps the white text readable on any picture.
                const Positioned.fill(
                  child: ColoredBox(color: AppColors.homeBannerImageScrim),
                ),
              ],
              Padding(
                padding: const EdgeInsets.all(AppDimensions.homeBannerPadding),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: AppDimensions.homeBannerTitleMaxWidth,
                      child: Text(
                        banner.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: AppDimensions.homeBannerTitleFontSize,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    // The text when there's no button; the card has room
                    // for one of the two under a two-line title.
                    if ((action ?? banner.text).isNotEmpty) ...[
                      const SizedBox(
                        height: AppDimensions.homeBannerContentGap,
                      ),
                      Text(
                        action ?? banner.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: action != null
                              ? FontWeight.w600
                              : FontWeight.w400,
                          fontSize: AppDimensions.homeBannerActionFontSize,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The top-level categories from `GET /api/categories` (see
/// [CategoriesBloc]); tapping one searches it.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CategoriesBloc>().state;
    final categories = state.topLevel;

    if (categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.dsBodyHorizontalPadding,
          vertical: AppDimensions.homeCategoryCardVerticalPadding,
        ),
        child: state.status == CategoriesStatus.failed
            ? LoadFailedMessage(
                message: AppStrings.homeCategoriesLoadFailed,
                fontSize: AppDimensions.homeCategoryLabelFontSize,
                onRetry: () => _loadHomeData(context),
              )
            : const SectionLoadingIndicator(
                size: AppDimensions.homeCategoryIconAreaHeight,
              ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(
        left: AppDimensions.dsBodyHorizontalPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < categories.length; i++) ...[
            _CategoryCard(category: categories[i]),
            if (i != categories.length - 1)
              const SizedBox(width: AppDimensions.homeCategoryRowGap),
          ],
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category});

  final HomeCategory category;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _searchCategory(context, category),
      child: Container(
        width: AppDimensions.homeCategoryCardWidth,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.homeCategoryCardHorizontalPadding,
          vertical: AppDimensions.homeCategoryCardVerticalPadding,
        ),
        decoration: BoxDecoration(
          color: AppColors.profileStatCardBackground,
          border: Border.all(color: AppColors.profileStatCardBorder),
          borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: AppDimensions.homeCategoryIconAreaHeight,
              child: Center(
                child: Text(
                  category.emoji,
                  style: const TextStyle(
                    fontSize: AppDimensions.homeCategoryEmojiFontSize,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.homeCategoryCardGap),
            Text(
              category.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: AppDimensions.homeCategoryLabelFontSize,
                color: AppColors.agroForest950,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders straight from a `ProviderListing` — title/location/price all
/// come from the listing object, never hardcoded here. Uses the listing's
/// first real photo when one exists, otherwise the Figma placeholder
/// fill (same convention as the Provider Offers screen's listing cards).
class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing});

  final PublicListing listing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.listing(context, listing.slug)),
      child: Container(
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
            ListingImage(
              url: listing.coverImageUrl,
              height: AppDimensions.homeListingCardImageHeight,
            ),
            Padding(
              padding: const EdgeInsets.all(
                AppDimensions.homeListingCardPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppDimensions.homeListingTitleFontSize,
                      color: AppColors.agroForest950,
                    ),
                  ),
                  const SizedBox(
                    height: AppDimensions.homeListingCardContentGap,
                  ),
                  Text(
                    listing.location,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: AppDimensions.homeListingLocationFontSize,
                      color: AppColors.profileSecondaryText,
                    ),
                  ),
                  const SizedBox(
                    height: AppDimensions.homeListingCardContentGap,
                  ),
                  Text(
                    listingPriceLabel(listing),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: AppDimensions.homeListingPriceFontSize,
                      color: AppColors.agroInk500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
