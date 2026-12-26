import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/api_response.dart';
import 'package:agroekoturizam/models/provider_profile.dart';

part 'provider_profile_event.dart';
part 'provider_profile_state.dart';

/// The signed-in host's provider profile, as the website handles it
/// (`ProviderPages`, `ProviderProfileMediaPage`):
///
/// - `GET /api/provider-profile/me` loads it (plus its pictures from
///   `GET /api/provider-profile/me/media`, for the logo).
/// - A draft or rejected profile is saved with `PUT /api/provider-profile/me`
///   and sent for review with `POST /api/provider-profile/me/submit`.
/// - An approved profile can't be changed directly: the changes go to an
///   admin as `POST /api/provider-profile/me/change-request`.
/// - The logo is uploaded to `POST /api/media` (purpose
///   `ProviderProfileImage`) and set as the profile's "Avatar" picture.
class ProviderProfileBloc
    extends Bloc<ProviderProfileEvent, ProviderProfileState> {
  ProviderProfileBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const ProviderProfileState()) {
    on<ProviderProfileRequested>(_onRequested);
    on<ProviderProfileSaved>(_onSaved);
    on<ProviderProfileSubmitted>(_onSubmitted);
  }

  final Dio _dio;

  static const profilePath = '/api/provider-profile/me';
  static const mediaPath = '/api/provider-profile/me/media';
  static const logoPurpose = 'ProviderProfileImage';

  Future<void> _onRequested(
    ProviderProfileRequested event,
    Emitter<ProviderProfileState> emit,
  ) async {
    // Starts empty: the old profile may belong to another account.
    emit(
      const ProviderProfileState(loadStatus: ProviderProfileLoadStatus.loading),
    );
    try {
      final data = await _send(() => _dio.get<Object?>(profilePath));
      if (data is! Map<String, dynamic>) {
        throw const ApiException(kind: ApiErrorKind.unknown);
      }
      final profile = ProviderProfile.fromJson(data);
      emit(
        state.copyWith(
          profile: profile,
          loadStatus: ProviderProfileLoadStatus.loaded,
        ),
      );
      emit(state.copyWith(logo: await _loadLogo()));
    } on ApiException {
      emit(state.copyWith(loadStatus: ProviderProfileLoadStatus.failed));
    }
  }

  /// The "Avatar" picture, or null (also when the list can't be loaded:
  /// the logo is not important enough to fail the screen).
  Future<ProviderProfileMedia?> _loadLogo() async {
    try {
      final data = await _send(() => _dio.get<Object?>(mediaPath));
      final items = data is Map<String, dynamic> ? data['items'] : data;
      if (items is! List) return null;
      for (final item in items) {
        if (item is Map<String, dynamic>) {
          final media = ProviderProfileMedia.fromJson(item);
          if (media.isAvatar) return media;
        }
      }
    } on ApiException {
      // No logo shown.
    }
    return null;
  }

  Future<void> _onSaved(
    ProviderProfileSaved event,
    Emitter<ProviderProfileState> emit,
  ) async {
    if (state.save.status == ProviderProfileActionStatus.sending) return;
    final current = state.profile;
    emit(
      state.copyWith(
        save: const ProviderProfileAction(
          status: ProviderProfileActionStatus.sending,
        ),
      ),
    );
    final changeRequest = current?.status == ProviderProfileStatus.approved;
    try {
      ProviderProfile? updated;
      if (changeRequest) {
        await _send(
          () => _dio.post<Object?>(
            '$profilePath/change-request',
            data: event.profile.toRequest(includeSlug: false),
          ),
        );
      } else {
        final data = await _send(
          () => _dio.put<Object?>(profilePath, data: event.profile.toRequest()),
        );
        updated = data is Map<String, dynamic>
            ? ProviderProfile.fromJson(data)
            : null;
      }

      final logoPath = event.logoPath;
      var logo = state.logo;
      var logoFailed = false;
      if (logoPath != null) {
        try {
          logo = await _saveLogo(logoPath, existing: state.logo);
        } on ApiException {
          logoFailed = true;
        }
      }

      emit(
        state.copyWith(
          profile: updated ?? (changeRequest ? current : event.profile),
          logo: logo,
          save: ProviderProfileAction(
            status: ProviderProfileActionStatus.done,
            changeRequested: changeRequest,
            logoFailed: logoFailed,
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          save: ProviderProfileAction(
            status: ProviderProfileActionStatus.failed,
            error: e,
          ),
        ),
      );
    }
  }

  /// Uploads the picture and makes it the profile's "Avatar" (replacing the
  /// old one, as the website's media page does).
  Future<ProviderProfileMedia?> _saveLogo(
    String path, {
    ProviderProfileMedia? existing,
  }) async {
    final MultipartFile file;
    try {
      file = await MultipartFile.fromFile(path);
    } on Object {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final uploaded = await _send(
      () => _dio.post<Object?>(
        '/api/media',
        data: FormData.fromMap({'file': file, 'purpose': logoPurpose}),
      ),
    );
    final mediaAssetId = uploaded is Map<String, dynamic>
        ? uploaded['id']?.toString()
        : null;
    if (mediaAssetId == null || mediaAssetId.isEmpty) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final body = {
      'mediaAssetId': mediaAssetId,
      'type': 'Avatar',
      'sortOrder': 1,
      'altText': null,
    };
    final data = await _send(
      () => existing != null && existing.id.isNotEmpty
          ? _dio.put<Object?>(
              '$mediaPath/${Uri.encodeComponent(existing.id)}',
              data: body,
            )
          : _dio.post<Object?>(mediaPath, data: body),
    );
    return data is Map<String, dynamic>
        ? ProviderProfileMedia.fromJson(data)
        : await _loadLogo();
  }

  Future<void> _onSubmitted(
    ProviderProfileSubmitted event,
    Emitter<ProviderProfileState> emit,
  ) async {
    if (state.submit.status == ProviderProfileActionStatus.sending) return;
    emit(
      state.copyWith(
        submit: const ProviderProfileAction(
          status: ProviderProfileActionStatus.sending,
        ),
      ),
    );
    final note = event.note?.trim() ?? '';
    try {
      final data = await _send(
        () => _dio.post<Object?>(
          '$profilePath/submit',
          data: {
            'responseNote': note.isEmpty ? null : note,
            'attachmentMediaAssetIds': const <String>[],
          },
        ),
      );
      emit(
        state.copyWith(
          profile: data is Map<String, dynamic>
              ? ProviderProfile.fromJson(data)
              : state.profile,
          submit: const ProviderProfileAction(
            status: ProviderProfileActionStatus.done,
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          submit: ProviderProfileAction(
            status: ProviderProfileActionStatus.failed,
            error: e,
          ),
        ),
      );
    }
  }

  /// Runs [request] and returns the envelope's `data`.
  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    final Response<Object?> response;
    try {
      response = await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
    final json = response.data;
    if (json is! Map<String, dynamic>) {
      throw const ApiException(kind: ApiErrorKind.unknown);
    }
    final envelope = ApiResponse<Object?>.fromJson(json, (data) => data);
    if (!envelope.success) throw ApiException.fromEnvelope(envelope);
    return envelope.data;
  }
}
