import 'package:flutter/material.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';

/// A listing photo from the backend. While it loads the space is a plain
/// soft-green fill; when there's no photo, or it fails to load, it shows
/// [ListingImagePlaceholder] (the app logo on soft green), like the website.
class ListingImage extends StatelessWidget {
  const ListingImage({
    super.key,
    required this.url,
    required this.height,
    this.width = double.infinity,
  });

  final String? url;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    final placeholder = ListingImagePlaceholder(width: width, height: height);
    final url = this.url;
    if (url == null) return placeholder;
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              width: width,
              height: height,
              color: AppColors.agroGreen100,
            ),
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }
}

/// Stands in for a listing without a photo: the app logo, fitted inside a
/// soft-green box. Mirrors the website's `public-default-image` (the project
/// logo with `object-fit: contain` on `--agro-soft-green`).
class ListingImagePlaceholder extends StatelessWidget {
  const ListingImagePlaceholder({
    super.key,
    required this.width,
    required this.height,
  });

  static const String logoAsset = 'assets/images/SplashScreen/logo.png';

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.agroGreen100,
      padding: const EdgeInsets.all(AppDimensions.listingPlaceholderPadding),
      child: Image.asset(logoAsset, fit: BoxFit.contain),
    );
  }
}
