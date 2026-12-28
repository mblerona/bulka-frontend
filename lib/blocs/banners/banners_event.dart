part of 'banners_bloc.dart';

sealed class BannersEvent {
  const BannersEvent();
}

/// Load (or reload) the Home banners in [languageCode].
final class BannersRequested extends BannersEvent {
  const BannersRequested(this.languageCode);

  final String languageCode;
}

/// A banner was tapped (counted for the admins' statistics).
final class BannerClicked extends BannersEvent {
  const BannerClicked(this.bannerId);

  final String bannerId;
}
