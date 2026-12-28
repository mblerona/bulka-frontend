part of 'banners_bloc.dart';

enum BannersStatus { initial, loading, loaded, failed }

final class BannersState {
  const BannersState({
    this.banners = const [],
    this.status = BannersStatus.initial,
    this.languageCode,
    this.error,
  });

  /// Empty (and the row hidden) until loaded, or when the admins have
  /// none running.
  final List<PromoBanner> banners;
  final BannersStatus status;

  /// The language [banners] are in (or are being loaded in).
  final String? languageCode;
  final ApiException? error;

  /// True when nothing is loaded or loading for [languageCode] yet.
  bool needsLoadFor(String languageCode) =>
      status == BannersStatus.initial ||
      status == BannersStatus.failed ||
      this.languageCode != languageCode;

  BannersState loading(String languageCode) => BannersState(
    banners: banners,
    status: BannersStatus.loading,
    languageCode: languageCode,
  );

  BannersState loaded(List<PromoBanner> banners, String languageCode) =>
      BannersState(
        banners: banners,
        status: BannersStatus.loaded,
        languageCode: languageCode,
      );

  BannersState failed(ApiException error) => BannersState(
    banners: banners,
    status: BannersStatus.failed,
    languageCode: languageCode,
    error: error,
  );
}
