import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/core/network/auth_interceptor.dart';
import 'package:agroekoturizam/core/network/token_storage.dart';
import 'package:agroekoturizam/models/auth_user.dart';
import 'package:agroekoturizam/models/registration_profile.dart';
import 'package:agroekoturizam/models/user_role.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Signs the user in and out, registers and verifies accounts, and holds
/// who is signed in. Tokens live in [TokenStorage]; attaching and
/// refreshing them is [AuthInterceptor]'s job.
///
/// Each request ends in an [AuthState] with its [AuthOperation] and
/// [AuthOperationStatus]; screens react to those with a `BlocListener`
/// (navigate on success, show the error on failure).
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({Dio? dio, TokenStorage? tokenStorage})
    : _dio = dio ?? ApiClient.instance.dio,
      _tokenStorage = tokenStorage ?? TokenStorage.instance,
      super(const AuthState()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegistrationRequested>(_onRegistrationRequested);
    on<AuthEmailVerificationRequested>(_onEmailVerificationRequested);
    on<AuthVerificationEmailResendRequested>(_onResendRequested);
    on<AuthSessionRestoreRequested>(_onSessionRestoreRequested);
    on<AuthPasswordResetCodeRequested>(_onPasswordResetCodeRequested);
    on<AuthPasswordResetRequested>(_onPasswordResetRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);
    on<AuthPreferredLanguageChanged>(_onPreferredLanguageChanged);
    on<AuthProfileUpdateRequested>(_onProfileUpdateRequested);
  }

  /// Languages the backend keeps for a user. The website only saves these
  /// two, so Albanian isn't sent (yet).
  static const backendLanguages = {'mk', 'en'};

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.login));
    try {
      final data = await _postWithoutAuth('/api/auth/login', {
        'email': event.email.trim(),
        'password': event.password,
      });
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      final user = await _startSession(data);
      emit(state.succeeded(user: user));
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  /// Creates a Tourist ([UserRole.buyer]) or Provider ([UserRole.owner])
  /// account. It doesn't sign the user in: the backend answers with
  /// `{ userId, status: "PendingVerification", emailVerificationRequired }`
  /// and the user logs in after confirming their email.
  Future<void> _onRegistrationRequested(
    AuthRegistrationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.register));
    try {
      final path = event.role == UserRole.owner
          ? '/api/auth/register/provider'
          : '/api/auth/register/buyer';
      final firstName = event.firstName.trim();
      final lastName = event.lastName.trim();
      final data = await _postWithoutAuth(path, {
        'email': event.email.trim(),
        'password': event.password,
        'firstName': firstName,
        'lastName': lastName,
        'displayName': '$firstName $lastName',
        'phone': event.phone.trim(),
        if (event.role == UserRole.owner)
          'businessName': event.businessName?.trim() ?? '',
        'acceptedTerms': true,
        'acceptedPrivacy': true,
      });
      // Assume verification is needed unless the backend explicitly says not.
      emit(
        state.succeeded(
          emailVerificationRequired:
              data is! Map<String, dynamic> ||
              data['emailVerificationRequired'] != false,
        ),
      );
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  /// Confirms the account with the code from the verification email. Does
  /// not sign the user in.
  Future<void> _onEmailVerificationRequested(
    AuthEmailVerificationRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.verifyEmail));
    try {
      await _postWithoutAuth('/api/auth/verify-email', {
        'email': event.email.trim(),
        'code': event.code.trim(),
      });
      emit(state.succeeded());
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  Future<void> _onResendRequested(
    AuthVerificationEmailResendRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.resendVerification));
    try {
      await _postWithoutAuth('/api/auth/resend-email-verification', {
        'email': event.email.trim(),
      });
      emit(state.succeeded());
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  /// Signs the user back in with the saved tokens by loading
  /// `GET /api/users/me` (same `user` shape as the login response). An
  /// expired access token is refreshed by [AuthInterceptor] on the way.
  /// Fails when there are no tokens or they no longer work; the user then
  /// logs in normally.
  Future<void> _onSessionRestoreRequested(
    AuthSessionRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.isLoggedIn) return;
    emit(state.started(AuthOperation.restoreSession));
    if (!await _hasSavedSession()) {
      emit(state.failed(const ApiException(kind: ApiErrorKind.unauthorized)));
      return;
    }
    try {
      final Response<Object?> response;
      try {
        response = await _dio.get<Object?>('/api/users/me');
      } on DioException catch (e) {
        throw ApiException.fromDio(e);
      }
      final json = response.data;
      if (json is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
      final data = envelope.data;
      if (!envelope.success || data is! Map<String, dynamic>) {
        throw ApiException.fromEnvelope(envelope);
      }
      final user = AuthUser.fromJson(data);
      if (user.role == null) {
        final refreshToken = await _tokenStorage.readRefreshToken();
        if (refreshToken != null) await _revokeSession(refreshToken);
        await _tokenStorage.clear();
        throw _unsupportedAccount();
      }
      emit(state.succeeded(user: user));
    } on ApiException catch (e) {
      // Tokens that were rejected are useless; keep them after e.g. a
      // network error so the next app start can try again.
      if (e.kind == ApiErrorKind.unauthorized) await _tokenStorage.clear();
      emit(state.failed(e));
    }
  }

  /// Secure storage can fail to open (e.g. a reset Android keystore); that
  /// just means there's no session to restore.
  Future<bool> _hasSavedSession() async {
    try {
      return await _tokenStorage.readRefreshToken() != null;
    } catch (e) {
      debugPrint('[Auth] Could not read the saved session: $e');
      return false;
    }
  }

  /// Forgot password: the backend emails a reset code.
  Future<void> _onPasswordResetCodeRequested(
    AuthPasswordResetCodeRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.requestPasswordReset));
    try {
      await _postWithoutAuth('/api/auth/forgot-password', {
        'email': event.email.trim(),
      });
      emit(state.succeeded());
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  /// Sets the new password. Doesn't sign the user in.
  Future<void> _onPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.resetPassword));
    try {
      await _postWithoutAuth('/api/auth/reset-password', {
        'email': event.email.trim(),
        'code': event.code.trim(),
        'password': event.newPassword,
      });
      emit(state.succeeded());
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  /// Ends the session on the backend (best effort) and always clears it
  /// locally, even if the request fails or there's no connection.
  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(AuthOperation.logout));
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken != null) await _revokeSession(refreshToken);
    await _tokenStorage.clear();
    emit(state.succeeded(signedOut: true));
  }

  /// `PUT /api/users/me` with the body the website sends: the name and
  /// phone from the form; display name, currency and city unchanged. The
  /// response is the updated user.
  Future<void> _onProfileUpdateRequested(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    if (user == null || state.isInProgress(AuthOperation.updateProfile)) {
      return;
    }
    emit(state.started(AuthOperation.updateProfile));
    final profile = RegistrationProfile(
      fullName: event.fullName.trim(),
      email: user.email,
      phone: event.phone.trim(),
      role: user.role ?? UserRole.buyer,
    );
    final displayName = user.displayName?.trim() ?? '';
    try {
      final updated = await _putUser('/api/users/me', {
        'firstName': profile.firstName,
        'lastName': profile.lastName,
        'displayName': displayName.isEmpty ? null : displayName,
        'phone': profile.phone,
        'preferredCurrencyCode': user.preferredCurrencyCode ?? 'MKD',
        'settlementId': user.city?.settlementId,
      });
      emit(state.succeeded(user: updated));
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  Future<void> _onPreferredLanguageChanged(
    AuthPreferredLanguageChanged event,
    Emitter<AuthState> emit,
  ) async {
    final code = event.languageCode.toLowerCase();
    final user = state.user;
    if (user == null ||
        !backendLanguages.contains(code) ||
        user.preferredLanguage?.toLowerCase() == code) {
      return;
    }
    try {
      final updated = await _putUser('/api/users/me/language', {
        'languageCode': code,
      });
      // Only the user changes; the latest request's status stays as it was.
      if (state.user?.id != updated.id) return;
      emit(
        AuthState(
          user: updated,
          operation: state.operation,
          status: state.status,
          error: state.error,
          emailVerificationRequired: state.emailVerificationRequired,
        ),
      );
    } on ApiException {
      // Not important enough to bother the user; tried again next change.
    }
  }

  /// PUTs [body] to [path] and returns the user from the envelope's `data`.
  Future<AuthUser> _putUser(String path, Map<String, Object?> body) async {
    final Response<Object?> response;
    try {
      response = await _dio.put<Object?>(path, data: body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    final data = envelope.data;
    if (!envelope.success || data is! Map<String, dynamic>) {
      throw ApiException.fromEnvelope(envelope);
    }
    return AuthUser.fromJson(data);
  }

  /// The tokens could no longer be refreshed ([AuthInterceptor] already
  /// cleared them); forget the user. `AgroEkoTurizamApp` sends them to Login.
  void _onSessionExpired(AuthSessionExpired event, Emitter<AuthState> emit) {
    emit(
      const AuthState(
        operation: AuthOperation.sessionExpired,
        status: AuthOperationStatus.succeeded,
      ),
    );
  }

  /// `PUT /api/users/me`, as the website's account page sends it: the whole
  /// editable account, so the fields the app doesn't edit (read first with
  /// `GET /api/users/me`) go back as they were. The response is the
  /// updated user; if it isn't, the user is fetched again.
  Future<void> _onProfileUpdateRequested(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state.user == null || state.isInProgress(AuthOperation.updateProfile)) {
      return;
    }
    emit(state.started(AuthOperation.updateProfile));
    try {
      Object? data;
      try {
        // The account as the backend has it now: the user kept since login
        // may lack the currency and city, which must not be cleared.
        final current = _envelopeData(
          (await _dio.get<Object?>('/api/users/me')).data,
        );
        if (current is! Map<String, dynamic>) {
          throw const ApiException(kind: ApiErrorKind.unknown);
        }
        final user = AuthUser.fromJson(current);
        final response = await _dio.put<Object?>(
          '/api/users/me',
          data: {
            'firstName': event.firstName.trim(),
            'lastName': event.lastName.trim(),
            'displayName': user.displayName,
            'phone': event.phone.trim(),
            'preferredCurrencyCode': user.preferredCurrencyCode,
            'settlementId': user.settlementId,
          },
        );
        data = _envelopeData(response.data);
        if (data is! Map<String, dynamic> || data['id'] is! String) {
          data = _envelopeData((await _dio.get<Object?>('/api/users/me')).data);
        }
      } on DioException catch (e) {
        throw ApiException.fromDio(e);
      }
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      emit(state.succeeded(user: AuthUser.fromJson(data)));
    } on ApiException catch (e) {
      emit(state.failed(e));
    }
  }

  /// The envelope's `data`; throws [ApiException] for a refusal.
  Object? _envelopeData(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }

  /// POSTs to an endpoint that doesn't need a signed-in user and returns
  /// the envelope's `data`. Throws [ApiException] on any failure.
  Future<Object?> _postWithoutAuth(
    String path,
    Map<String, Object?> body,
  ) async {
    final Response<Object?> response;
    try {
      response = await _dio.post<Object?>(
        path,
        data: body,
        options: Options(extra: {skipAuth: true}),
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) return null; // e.g. an empty 200
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }

  /// Stores the tokens from a login-style response and returns the user.
  Future<AuthUser> _startSession(Map<String, dynamic> data) async {
    if (data['twoFactorChallenge'] != null) {
      // TODO: support 2FA via /api/auth/2fa/challenge/verify.
      throw ApiException(
        kind: ApiErrorKind.badRequest,
        customMessage: () => AppStrings.loginErrorTwoFactorUnsupported,
      );
    }

    final accessToken = data['accessToken'] as String?;
    final refreshToken = data['refreshToken'] as String?;
    final userJson = data['user'];
    if (accessToken == null ||
        refreshToken == null ||
        userJson is! Map<String, dynamic>) {
      debugPrint(
        '[Auth] Login response is missing fields — '
        'accessToken: ${accessToken != null}, '
        'refreshToken: ${refreshToken != null}, '
        'user: ${userJson is Map}',
      );
      throw const ApiException(kind: ApiErrorKind.unknown);
    }

    final user = AuthUser.fromJson(userJson);
    if (user.role == null) {
      // Not a Tourist or Provider account: end the session the backend
      // just opened, and never store its tokens.
      await _revokeSession(refreshToken);
      throw _unsupportedAccount();
    }

    await _tokenStorage.save(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    return user;
  }

  /// The app is only for Tourist and Provider accounts (not e.g. Admin).
  static ApiException _unsupportedAccount() => ApiException(
    kind: ApiErrorKind.badRequest,
    customMessage: () => AppStrings.loginErrorUnsupportedAccount,
  );

  /// Best effort: asks the backend to end the session. Failures are ignored.
  Future<void> _revokeSession(String refreshToken) async {
    try {
      await _dio.post<void>(
        '/api/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    } on DioException {
      // Ignored: the session isn't stored locally either way.
    }
  }
}
