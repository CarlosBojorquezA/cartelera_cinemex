import 'package:cartelera_cinemex/core/errors/app_failure.dart';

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

class Reservation {
  const Reservation({
    required this.code,
    required this.seats,
    required this.total,
  });

  final String code;
  final List<String> seats;
  final int total;
}

abstract interface class BookingRepository {
  Future<SeatMap> getSeatMap(String showtimeId);
  Future<String> reserve({
    required String showtimeId,
    required List<String> seats,
    required int ticketCount,
  });
}

/// Caso de uso: valida localmente y confirma con el servidor (simulación).
class CreateReservation {
  const CreateReservation(this._repository);

  final BookingRepository _repository;

  Future<Reservation> call({
    required String showtimeId,
    required String format,
    required Map<TicketType, int> tickets,
    required Set<String> seats,
    required SeatMap seatMap,
  }) async {
    final failure = validateBooking(
      tickets: tickets,
      seats: seats,
      seatMap: seatMap,
    );
    if (failure != null) throw failure;
    final sortedSeats = seats.toList()..sort();
    final code = await _repository.reserve(
      showtimeId: showtimeId,
      seats: sortedSeats,
      ticketCount: ticketCount(tickets),
    );
    return Reservation(
      code: code,
      seats: sortedSeats,
      total: totalPrice(tickets, format),
    );
  }
}
