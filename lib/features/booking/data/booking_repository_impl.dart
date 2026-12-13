import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/network/api_client.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<SeatMap> getSeatMap(String showtimeId) async {
    final json = await _api.get(
      '/showtimes/${Uri.encodeComponent(showtimeId)}/seats',
    );
    try {
      final map = json as Map<String, dynamic>;
      return SeatMap(
        rows: (map['rows'] as List).cast<String>(),
        seatsPerRow: map['seatsPerRow'] as int,
        occupied: (map['occupied'] as List).cast<String>().toSet(),
      );
    } on TypeError catch (e) {
      throw DataFailure(cause: e);
    }
  }

  @override
  Future<String> reserve({
    required String showtimeId,
    required List<String> seats,
    required int ticketCount,
  }) async {
    final json = await _api.post('/reservations', {
      'showtimeId': showtimeId,
      'seats': seats,
      'ticketCount': ticketCount,
    });
    final code = json is Map ? json['code'] : null;
    if (code is! String) throw DataFailure(cause: json);
    return code;
  }
}
