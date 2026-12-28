import 'package:agroekoturizam/models/public_listing.dart';

/// A promotional banner from `GET /api/banners` (placement `Homepage`),
/// shown in Tourist Home's horizontally scrolling row.
class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.title,
    this.text = '',
    this.imageUrl,
    this.ctaLabel,
    this.ctaUrl,
  });

  factory PromoBanner.fromJson(Map<String, dynamic> json) {
    String? optional(String key) {
      final value = (json[key] as String?)?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    return PromoBanner(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      text: json['text'] as String? ?? '',
      imageUrl: resolveMediaUrl(optional('imageUrl')),
      ctaLabel: optional('ctaLabel'),
      ctaUrl: optional('ctaUrl'),
    );
  }

  final String id;
  final String title;
  final String text;
  final String? imageUrl;

  /// The button text ("Погледни ги →"), if any.
  final String? ctaLabel;

  /// A website path ("/listings/kuka-kaj-mila", "/listings?regionId=…")
  /// or an https link.
  final String? ctaUrl;

  /// Where tapping the banner leads in the app.
  BannerTarget get target {
    final url = ctaUrl;
    if (url == null || !url.startsWith('/') || url.startsWith('//')) {
      return const BannerTarget.search();
    }
    final uri = Uri.parse(url);
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.length == 2 && segments.first == 'listings') {
      return BannerTarget.listing(segments[1]);
    }
    if (segments.length == 1 && segments.first == 'listings') {
      return BannerTarget.search(
        regionId: uri.queryParameters['regionId'],
        categoryId: uri.queryParameters['categoryId'],
      );
    }
    return const BannerTarget.search();
  }
}

/// A listing (by slug), or Search Results (optionally filtered). Links the
/// app has no screen for open Search Results, as the website falls back to
/// its listings page.
class BannerTarget {
  const BannerTarget.listing(String this.listingSlug)
    : regionId = null,
      categoryId = null;

  const BannerTarget.search({this.regionId, this.categoryId})
    : listingSlug = null;

  final String? listingSlug;
  final String? regionId;
  final String? categoryId;
}
