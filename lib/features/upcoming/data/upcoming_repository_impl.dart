import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/network/api_client.dart';
import 'package:cartelera_cinemex/features/upcoming/domain/upcoming.dart';

class UpcomingRepositoryImpl implements UpcomingRepository {
  UpcomingRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<UpcomingMovie>> getUpcoming() async {
    final json = await _api.get('/upcoming');
    try {
      return [
        for (final j in (json as List).cast<Map<String, dynamic>>())
          UpcomingMovie(
            id: j['id'] as int,
            title: j['title'] as String,
            posterUrl: j['posterUrl'] as String?,
            releaseDate: DateTime.parse(j['releaseDate'] as String),
          ),
      ];
    } on TypeError catch (e) {
      throw DataFailure(cause: e);
    } on FormatException catch (e) {
      throw DataFailure(cause: e);
    }
  }
}
