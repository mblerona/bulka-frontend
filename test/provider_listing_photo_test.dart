import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agroekoturizam/models/provider_listing.dart';
import 'package:agroekoturizam/widgets/listing_image.dart';
import 'package:agroekoturizam/widgets/provider_listing_photo.dart';
import 'package:agroekoturizam/widgets/xfile_image.dart';

void main() {
  ProviderListing listing({String? imageUrl, List<String> photos = const []}) =>
      ProviderListing(
        id: 'l1',
        title: 'асдф',
        status: ListingStatus.active,
        location: 'Башино Село, Велес',
        updatedAt: DateTime(2026),
        imageUrl: imageUrl,
        photoPaths: photos,
      );

  Future<void> pump(WidgetTester tester, ProviderListing listing) =>
      tester.pumpWidget(
        MaterialApp(
          home: ProviderListingPhoto(listing: listing, width: 100, height: 80),
        ),
      );

  testWidgets('a backend listing shows its photo from the backend', (
    tester,
  ) async {
    await pump(tester, listing(imageUrl: 'https://test/media/a.jpg'));
    final image = tester.widget<ListingImage>(find.byType(ListingImage));
    expect(image.url, 'https://test/media/a.jpg');
    expect(find.byType(XFileImage), findsNothing);
  });

  testWidgets('a listing made on this device shows its picked photo', (
    tester,
  ) async {
    await pump(tester, listing(photos: ['/photos/a.jpg']));
    expect(find.byType(XFileImage), findsOneWidget);
    expect(find.byType(ListingImage), findsNothing);
  });

  testWidgets('no photo at all: the logo placeholder, like the website', (
    tester,
  ) async {
    await pump(tester, listing());
    expect(find.byType(ListingImage), findsNothing);
    expect(find.byType(XFileImage), findsNothing);
    expect(find.byType(ListingImagePlaceholder), findsOneWidget);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(
      (logo.image as AssetImage).assetName,
      ListingImagePlaceholder.logoAsset,
    );
  });

  testWidgets('a listing image without a URL shows the logo placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ListingImage(url: null, height: 80)),
    );
    expect(find.byType(ListingImagePlaceholder), findsOneWidget);
  });
}
