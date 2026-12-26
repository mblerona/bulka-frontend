part of 'account_bloc.dart';

sealed class AccountEvent {
  const AccountEvent();
}

/// Download the signed-in user's personal data as a ZIP file.
class PersonalDataExportRequested extends AccountEvent {
  const PersonalDataExportRequested();
}

/// The delete dialog opened: forget the previous attempt's error.
class AccountDeletionDialogOpened extends AccountEvent {
  const AccountDeletionDialogOpened();
}

/// Delete the signed-in user's account. [confirmation] must be the
/// account's email; [currentPassword] may be empty (sent as `null`).
class AccountDeletionRequested extends AccountEvent {
  const AccountDeletionRequested({
    required this.confirmation,
    required this.currentPassword,
  });

  final String confirmation;
  final String currentPassword;
}
