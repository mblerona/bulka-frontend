part of 'provider_profile_bloc.dart';

enum ProviderProfileLoadStatus { initial, loading, loaded, failed }

enum ProviderProfileActionStatus { idle, sending, done, failed }

/// The latest save or submit.
final class ProviderProfileAction {
  const ProviderProfileAction({
    this.status = ProviderProfileActionStatus.idle,
    this.error,
    this.changeRequested = false,
    this.logoFailed = false,
  });

  final ProviderProfileActionStatus status;

  /// Its message is in the app's language.
  final ApiException? error;

  /// The profile is approved, so the changes went to an admin as a change
  /// request instead of being saved.
  final bool changeRequested;

  /// The profile was saved, but the logo couldn't be uploaded.
  final bool logoFailed;
}

final class ProviderProfileState {
  const ProviderProfileState({
    this.profile,
    this.logo,
    this.loadStatus = ProviderProfileLoadStatus.initial,
    this.save = const ProviderProfileAction(),
    this.submit = const ProviderProfileAction(),
  });

  /// Null until loaded.
  final ProviderProfile? profile;
  final ProviderProfileMedia? logo;
  final ProviderProfileLoadStatus loadStatus;
  final ProviderProfileAction save;
  final ProviderProfileAction submit;

  ProviderProfileState copyWith({
    ProviderProfile? profile,
    ProviderProfileMedia? logo,
    ProviderProfileLoadStatus? loadStatus,
    ProviderProfileAction? save,
    ProviderProfileAction? submit,
  }) => ProviderProfileState(
    profile: profile ?? this.profile,
    logo: logo ?? this.logo,
    loadStatus: loadStatus ?? this.loadStatus,
    save: save ?? this.save,
    submit: submit ?? this.submit,
  );
}
