import 'dart:convert';

import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Boletos comprados guardados como JSON en el teléfono.
class LocalTicketStore implements TicketStore {
  LocalTicketStore({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  static const _key = 'purchased_tickets';
  final SharedPreferencesAsync _prefs;

  @override
  Future<List<PurchasedTicket>> all() async {
    final raw = await _prefs.getStringList(_key) ?? const [];
    try {
      return [
        for (final s in raw.reversed)
          _fromJson(jsonDecode(s) as Map<String, dynamic>),
      ];
    } on FormatException catch (e) {
      throw DataFailure(cause: e);
    } on TypeError catch (e) {
      throw DataFailure(cause: e);
    } on ArgumentError catch (e) {
      throw DataFailure(cause: e);
    }
  }

  @override
  Future<void> add(PurchasedTicket ticket) async {
    final raw = await _prefs.getStringList(_key) ?? const [];
    await _prefs.setStringList(_key, [...raw, jsonEncode(_toJson(ticket))]);
  }

  static Map<String, Object> _toJson(PurchasedTicket t) => {
    'code': t.code,
    'movieTitle': t.movieTitle,
    'cinemaName': t.cinemaName,
    'startsAt': t.startsAt.toIso8601String(),
    'format': t.format,
    'seats': t.seats,
    'tickets': {for (final e in t.tickets.entries) e.key.name: e.value},
    'total': t.total,
    'purchasedAt': t.purchasedAt.toIso8601String(),
  };

  static PurchasedTicket _fromJson(Map<String, dynamic> j) => PurchasedTicket(
    code: j['code'] as String,
    movieTitle: j['movieTitle'] as String,
    cinemaName: j['cinemaName'] as String,
    startsAt: DateTime.parse(j['startsAt'] as String),
    format: j['format'] as String,
    seats: (j['seats'] as List).cast<String>(),
    tickets: {
      for (final e in (j['tickets'] as Map<String, dynamic>).entries)
        TicketType.values.byName(e.key): e.value as int,
    },
    total: j['total'] as int,
    purchasedAt: DateTime.parse(j['purchasedAt'] as String),
  );
}
