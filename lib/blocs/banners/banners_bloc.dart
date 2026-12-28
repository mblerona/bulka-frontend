import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:agroekoturizam/core/network/api_client.dart';
import 'package:agroekoturizam/core/network/api_exception.dart';
import 'package:agroekoturizam/core/network/public_api.dart';
import 'package:agroekoturizam/models/promo_banner.dart';

part 'banners_event.dart';
part 'banners_state.dart';

/// Tourist Home's promo banners, as the website's home page does it:
/// `GET /api/banners?placement=Homepage&lang=…`, then
/// `POST /api/banners/{id}/impression` for each banner shown and
/// `POST /api/banners/{id}/click` when one is tapped. The counts are for
/// the admins' statistics; a failed one is ignored.
class BannersBloc extends Bloc<BannersEvent, BannersState> {
  BannersBloc({Dio? dio})
    : _dio = dio ?? ApiClient.instance.dio,
      super(const BannersState()) {
    on<BannersRequested>(_onRequested);
    on<BannerClicked>((event, emit) => _track(event.bannerId, 'click'));
  }

  final Dio _dio;

  static const placement = 'Homepage';

  int _latestRequest = 0;

  // Each banner's impression is counted once per app session, not on
  // every visit to Home.
  final Set<String> _counted = {};

  Future<void> _onRequested(
    BannersRequested event,
    Emitter<BannersState> emit,
  ) async {
    final request = ++_latestRequest;
    emit(state.loading(event.languageCode));
    try {
      final json = await getPublicList(
        _dio,
        '/api/banners',
        query: {'placement': placement, 'lang': event.languageCode},
      );
      if (request != _latestRequest) return;
      final banners = [
        for (final item in json)
          if (item['id'] != null) PromoBanner.fromJson(item),
      ];
      emit(state.loaded(banners, event.languageCode));
      for (final banner in banners) {
        if (_counted.add(banner.id)) _track(banner.id, 'impression');
      }
    } on ApiException catch (e) {
      if (request != _latestRequest) return;
      emit(state.failed(e));
    }
  }

  void _track(String bannerId, String kind) {
    _dio
        .post<Object?>('/api/banners/${Uri.encodeComponent(bannerId)}/$kind')
        .ignore();
  }
}
