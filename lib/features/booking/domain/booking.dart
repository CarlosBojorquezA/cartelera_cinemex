import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';

enum TicketType {
  adulto('Adulto'),
  nino('Niño'),
  adultoMayor('Adulto mayor'),
  estudiante('Estudiante');

  const TicketType(this.label);

  final String label;
}

/// Precios centralizados, en pesos enteros para evitar errores de redondeo.
abstract final class TicketPrices {
  static const base = {
    TicketType.adulto: 89,
    TicketType.nino: 65,
    TicketType.adultoMayor: 55,
    TicketType.estudiante: 70,
  };

  /// Cargo extra por formato de la función.
  static const formatSurcharge = {'3D': 20, 'IMAX': 45};

  static const maxTicketsPerPurchase = 10;
}

int unitPrice(TicketType type, String format) =>
    TicketPrices.base[type]! + (TicketPrices.formatSurcharge[format] ?? 0);

int ticketCount(Map<TicketType, int> tickets) =>
    tickets.values.fold(0, (sum, n) => sum + n);

int totalPrice(Map<TicketType, int> tickets, String format) => tickets.entries
    .fold(0, (sum, e) => sum + unitPrice(e.key, format) * e.value);

class SeatMap {
  const SeatMap({
    required this.rows,
    required this.seatsPerRow,
    required this.occupied,
  });

  final List<String> rows;
  final int seatsPerRow;
  final Set<String> occupied;

  bool exists(String seat) {
    final match = RegExp(r'^([A-Z])(\d{1,2})$').firstMatch(seat);
    if (match == null || !rows.contains(match[1])) return false;
    final n = int.parse(match[2]!);
    return n >= 1 && n <= seatsPerRow;
  }
}

/// Valida una compra. Devuelve null si es válida.
ValidationFailure? validateBooking({
  required Map<TicketType, int> tickets,
  required Set<String> seats,
  required SeatMap seatMap,
}) {
  final count = ticketCount(tickets);
  if (tickets.values.any((n) => n < 0)) {
    return const ValidationFailure('Cantidad de boletos inválida.');
  }
  if (count == 0) {
    return const ValidationFailure('Elige al menos un boleto.');
  }
  if (count > TicketPrices.maxTicketsPerPurchase) {
    return const ValidationFailure(
      'Máximo ${TicketPrices.maxTicketsPerPurchase} boletos por compra.',
    );
  }
  if (!seats.every(seatMap.exists)) {
    return const ValidationFailure('Seleccionaste un asiento inexistente.');
  }
  if (seats.any(seatMap.occupied.contains)) {
    return const ValidationFailure('Uno de los asientos ya está ocupado.');
  }
  if (seats.length != count) {
    return ValidationFailure(
      'Selecciona $count ${count == 1 ? 'asiento' : 'asientos'} '
      '(llevas ${seats.length}).',
    );
  }
  return null;
}

/// Boleto comprado (simulado), con lo necesario para mostrarlo después.
class PurchasedTicket {
  const PurchasedTicket({
    required this.code,
    required this.movieTitle,
    required this.cinemaName,
    required this.startsAt,
    required this.format,
    required this.seats,
    required this.tickets,
    required this.total,
    required this.purchasedAt,
  });

  final String code;
  final String movieTitle;
  final String cinemaName;
  final DateTime startsAt;
  final String format;
  final List<String> seats;

  /// Solo los tipos con al menos un boleto.
  final Map<TicketType, int> tickets;
  final int total;
  final DateTime purchasedAt;
}

abstract interface class BookingRepository {
  Future<SeatMap> getSeatMap(String showtimeId);
  Future<String> reserve({
    required String showtimeId,
    required List<String> seats,
    required int ticketCount,
  });
}

/// Boletos comprados guardados en el teléfono.
abstract interface class TicketStore {
  /// Del más reciente al más antiguo.
  Future<List<PurchasedTicket>> all();
  Future<void> add(PurchasedTicket ticket);
}

/// Caso de uso: valida localmente, confirma con el servidor (simulación) y
/// guarda el boleto en "Tus boletos".
class CreateReservation {
  const CreateReservation(this._repository, this._store);

  final BookingRepository _repository;
  final TicketStore _store;

  Future<PurchasedTicket> call({
    required Showtime showtime,
    required String movieTitle,
    required String cinemaName,
    required Map<TicketType, int> tickets,
    required Set<String> seats,
    required SeatMap seatMap,
    DateTime? now,
  }) async {
    final failure = validateBooking(
      tickets: tickets,
      seats: seats,
      seatMap: seatMap,
    );
    if (failure != null) throw failure;
    final sortedSeats = seats.toList()..sort();
    final code = await _repository.reserve(
      showtimeId: showtime.id,
      seats: sortedSeats,
      ticketCount: ticketCount(tickets),
    );
    final ticket = PurchasedTicket(
      code: code,
      movieTitle: movieTitle,
      cinemaName: cinemaName,
      startsAt: showtime.startsAt,
      format: showtime.format,
      seats: sortedSeats,
      tickets: {
        for (final e in tickets.entries)
          if (e.value > 0) e.key: e.value,
      },
      total: totalPrice(tickets, showtime.format),
      purchasedAt: now ?? DateTime.now(),
    );
    await _store.add(ticket);
    return ticket;
  }
}
