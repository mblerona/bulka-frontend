part of 'account_bloc.dart';

enum AccountExportStatus { idle, preparing, ready, failed }

enum AccountDeletionStatus { idle, sending, deleted, failed }

class AccountExport {
  const AccountExport({
    this.status = AccountExportStatus.idle,
    this.filePath,
    this.error,
  });

  final AccountExportStatus status;

  /// Where the ZIP was saved, once [status] is ready.
  final String? filePath;

  /// The backend's (translated) reason, when it gave one.
  final String? error;
}

class AccountDeletion {
  const AccountDeletion({this.status = AccountDeletionStatus.idle, this.error});

  final AccountDeletionStatus status;

  /// The backend's (translated) reason, e.g. wrong password or bookings
  /// that are still open.
  final String? error;
}

class AccountState {
  const AccountState({
    this.export = const AccountExport(),
    this.deletion = const AccountDeletion(),
  });

  final AccountExport export;
  final AccountDeletion deletion;

  AccountState copyWith({AccountExport? export, AccountDeletion? deletion}) =>
      AccountState(
        export: export ?? this.export,
        deletion: deletion ?? this.deletion,
      );
}
