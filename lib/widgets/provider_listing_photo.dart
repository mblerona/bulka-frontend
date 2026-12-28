import 'package:flutter/material.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/widgets/listing_image.dart';
import 'package:agroekoturizam/widgets/xfile_image.dart';

/// A booked listing's photo: the backend image ([ProviderListing.imageUrl])
/// for backend listings, the first picked photo for listings made on this
/// device, or a plain [placeholderColor] fill when there's neither (or
/// while the image loads, or if it fails).
class ProviderListingPhoto extends StatelessWidget {
  const ProviderListingPhoto({
    super.key,
    required this.listing,
    required this.width,
    required this.height,
    required this.placeholderColor,
  });

  final ProviderListing listing;
  final double width;
  final double height;
  final Color placeholderColor;

  @override
  Widget build(BuildContext context) {
    final url = listing.imageUrl;
    if (url != null) {
      return ListingImage(
        url: url,
        width: width,
        height: height,
        placeholderColor: placeholderColor,
      );
    }
    if (listing.photoPaths.isNotEmpty) {
      return XFileImage(
        path: listing.photoPaths.first,
        width: width,
        height: height,
        fit: BoxFit.cover,
      );
    }
    return Container(width: width, height: height, color: placeholderColor);
  }
}
