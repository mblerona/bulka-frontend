import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';

part 'account_event.dart';
part 'account_state.dart';

/// The Settings screen's GDPR actions on the signed-in user's own account.
/// Paths and bodies are taken from the website (`AccountPage`):
///
/// - `GET /api/users/me/personal-data/export.zip` returns a ZIP file (not
///   the usual JSON envelope). It's saved to the app's temporary folder
///   under the name from `Content-Disposition`, and the screen offers it
///   through the share sheet.
/// - `POST /api/users/me/delete` with `{ currentPassword, confirmation }`
///   (confirmation = the account's email; the password is `null` when left
///   empty) anonymises the data and closes the account for good.
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc({Dio? dio, Future<Directory> Function()? saveDirectory})
    : _dio = dio ?? ApiClient.instance.dio,
      _saveDirectory = saveDirectory ?? getTemporaryDirectory,
      super(const AccountState()) {
    on<PersonalDataExportRequested>(_onExportRequested);
    on<AccountDeletionRequested>(_onDeletionRequested);
    on<AccountDeletionDialogOpened>(
      (event, emit) => emit(state.copyWith(deletion: const AccountDeletion())),
    );
  }

  static const exportPath = '/api/users/me/personal-data/export.zip';
  static const deletePath = '/api/users/me/delete';

  /// The website's name for the file when the server doesn't send one.
  static const fallbackFileName = 'agroeco-personal-data.zip';

  final Dio _dio;
  final Future<Directory> Function() _saveDirectory;

  Future<void> _onExportRequested(
    PersonalDataExportRequested event,
    Emitter<AccountState> emit,
  ) async {
    if (state.export.status == AccountExportStatus.preparing) return;
    emit(
      state.copyWith(
        export: const AccountExport(status: AccountExportStatus.preparing),
      ),
    );
    try {
      final Response<List<int>> response;
      try {
        response = await _dio.get<List<int>>(
          exportPath,
          options: Options(
            responseType: ResponseType.bytes,
            // The archive is built on request and can be large.
            receiveTimeout: const Duration(minutes: 2),
          ),
        );
      } on DioException catch (e) {
        throw _exceptionFromBytes(e);
      }
      final bytes = response.data ?? const <int>[];
      if (bytes.isEmpty) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      final name = fileNameFrom(response.headers.value('content-disposition'));
      final directory = await _saveDirectory();
      final file = File('${directory.path}${Platform.pathSeparator}$name');
      await file.writeAsBytes(bytes, flush: true);
      emit(
        state.copyWith(
          export: AccountExport(
            status: AccountExportStatus.ready,
            filePath: file.path,
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          export: AccountExport(
            status: AccountExportStatus.failed,
            error: e.message,
          ),
        ),
      );
    } on FileSystemException {
      emit(
        state.copyWith(
          export: const AccountExport(status: AccountExportStatus.failed),
        ),
      );
    }
  }

  Future<void> _onDeletionRequested(
    AccountDeletionRequested event,
    Emitter<AccountState> emit,
  ) async {
    if (state.deletion.status == AccountDeletionStatus.sending) return;
    emit(
      state.copyWith(
        deletion: const AccountDeletion(status: AccountDeletionStatus.sending),
      ),
    );
    try {
      final Response<Object?> response;
      try {
        response = await _dio.post<Object?>(
          deletePath,
          data: {
            'currentPassword': event.currentPassword.isEmpty
                ? null
                : event.currentPassword,
            'confirmation': event.confirmation.trim(),
          },
        );
      } on DioException catch (e) {
        throw ApiException.fromDio(e);
      }
      final json = response.data;
      if (json is Map<String, dynamic>) {
        final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
        if (!envelope.success) throw ApiException.fromEnvelope(envelope);
      }
      emit(
        state.copyWith(
          deletion: const AccountDeletion(
            status: AccountDeletionStatus.deleted,
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          deletion: AccountDeletion(
            status: AccountDeletionStatus.failed,
            error: e.message,
          ),
        ),
      );
    }
  }

  /// The file name from a `Content-Disposition` header (`filename*=` or
  /// `filename=`), reduced to a safe name, or [fallbackFileName].
  static String fileNameFrom(String? contentDisposition) {
    String? name;
    if (contentDisposition != null) {
      final extended = RegExp(
        r"filename\*\s*=\s*(?:UTF-8'')?([^;]+)",
        caseSensitive: false,
      ).firstMatch(contentDisposition);
      final plain = RegExp(
        r'filename\s*=\s*"?([^";]+)"?',
        caseSensitive: false,
      ).firstMatch(contentDisposition);
      if (extended != null) {
        try {
          name = Uri.decodeComponent(extended.group(1)!.trim());
        } on ArgumentError {
          name = null;
        }
      }
      name ??= plain?.group(1)?.trim();
    }
    // Keep only the last path part and characters that are safe in a file
    // name, so a header can't point outside the folder.
    name = name?.split(RegExp(r'[\\/]')).last;
    name = name?.replaceAll(RegExp(r'[^A-Za-z0-9._ -]'), '_').trim();
    if (name == null || name.isEmpty || name.startsWith('.')) {
      return fallbackFileName;
    }
    return name;
  }

  /// A failed bytes request keeps its error body as bytes; read the JSON
  /// envelope's errors out of it so they can be translated as usual.
  static ApiException _exceptionFromBytes(DioException e) {
    final data = e.response?.data;
    if (data is List<int>) {
      try {
        final json = jsonDecode(utf8.decode(data));
        if (json is Map<String, dynamic>) {
          return ApiException.fromDio(
            DioException(
              requestOptions: e.requestOptions,
              response: Response(
                requestOptions: e.requestOptions,
                statusCode: e.response?.statusCode,
                data: json,
              ),
              type: e.type,
            ),
          );
        }
      } on FormatException {
        // Not JSON: fall through to the plain status-based error.
      }
    }
    return ApiException.fromDio(e);
  }
}
