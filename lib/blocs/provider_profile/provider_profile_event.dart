part of 'provider_profile_bloc.dart';

sealed class ProviderProfileEvent {
  const ProviderProfileEvent();
}

/// Load the signed-in host's profile (and logo).
final class ProviderProfileRequested extends ProviderProfileEvent {
  const ProviderProfileRequested();
}

/// Save the form. An approved profile sends a change request instead.
/// [logoPath] is a newly picked logo, uploaded after the profile is saved.
final class ProviderProfileSaved extends ProviderProfileEvent {
  const ProviderProfileSaved(this.profile, {this.logoPath});

  final ProviderProfile profile;
  final String? logoPath;
}

/// Send a draft or rejected profile for an admin's review. [note] says what
/// was fixed (the backend wants one after a rejection).
final class ProviderProfileSubmitted extends ProviderProfileEvent {
  const ProviderProfileSubmitted({this.note});

  final String? note;
}
