import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/domain/proximity.dart';
import 'package:cartelera_cinemex/features/upcoming/domain/upcoming.dart';
import 'package:flutter_test/flutter_test.dart';

const culiacan = GeoPoint(24.8091, -107.3940);
const cinemas = [
  Cinema(id: 'cul', name: 'Culiacán', city: 'Culiacán', location: culiacan),
  Cinema(
    id: 'maz',
    name: 'Mazatlán',
    city: 'Mazatlán',
    location: GeoPoint(23.2494, -106.4111),
  ),
  Cinema(
    id: 'cdmx',
    name: 'CDMX',
    city: 'CDMX',
    location: GeoPoint(19.4270, -99.1676),
  ),
];
const movies = [
  Movie(id: 1, title: 'Solo Culiacán', posterUrl: null, cinemaIds: {'cul'}),
  Movie(id: 2, title: 'Solo CDMX', posterUrl: null, cinemaIds: {'cdmx'}),
];

void main() {
  group('proximidad', () {
    test('distancia Culiacán–Mazatlán ≈ 197 km', () {
      expect(distanceKm(culiacan, cinemas[1].location), closeTo(197, 5));
    });

    test('muestra solo películas de cines dentro del radio', () {
      final catalog = buildNearbyCatalog(culiacan, cinemas, movies);
      expect(catalog.cinemas.map((c) => c.cinema.id), ['cul']);
      expect(catalog.movies.map((m) => m.id), [1]);
      expect(catalog.outsideCoverage, isFalse);
    });

    test('fuera de cobertura usa los cines más cercanos', () {
      const tijuana = GeoPoint(32.5149, -117.0382);
      final catalog = buildNearbyCatalog(tijuana, cinemas, movies);
      expect(catalog.outsideCoverage, isTrue);
      expect(catalog.cinemas.map((c) => c.cinema.id), ['cul', 'maz']);
    });
  });

  group('precios y validación de compra', () {
    const map = SeatMap(rows: ['A', 'B'], seatsPerRow: 4, occupied: {'A1'});

    test('el precio depende del tipo de boleto y del formato', () {
      final tickets = {TicketType.adulto: 2, TicketType.nino: 1};
      expect(totalPrice(tickets, '2D'), 89 * 2 + 65);
      expect(totalPrice(tickets, 'IMAX'), (89 + 45) * 2 + 65 + 45);
      expect(unitPrice(TicketType.adultoMayor, '3D'), 55 + 20);
    });

    test('rechaza compras inválidas', () {
      String? check(Map<TicketType, int> t, Set<String> s) =>
          validateBooking(tickets: t, seats: s, seatMap: map)?.message;

      expect(check({}, {}), contains('al menos un boleto'));
      expect(check({TicketType.adulto: 11}, {}), contains('Máximo'));
      expect(check({TicketType.adulto: -1, TicketType.nino: 2}, {}), isNotNull);
      expect(check({TicketType.adulto: 1}, {'A1'}), contains('ocupado'));
      expect(check({TicketType.adulto: 1}, {'C1'}), contains('inexistente'));
      expect(check({TicketType.adulto: 1}, {'A5'}), contains('inexistente'));
      expect(check({TicketType.adulto: 2}, {'A2'}), contains('Selecciona 2'));
      expect(check({TicketType.adulto: 2}, {'A2', 'B4'}), isNull);
    });

    final showtime = Showtime(
      id: 's',
      movieId: 1,
      cinemaId: 'cul',
      startsAt: DateTime(2026, 12, 20, 18),
      format: '2D',
    );

    test('CreateReservation no llama al servidor si la compra es inválida', () {
      final repo = _FakeBookingRepository();
      final store = _MemoryTicketStore();
      expect(
        CreateReservation(repo, store)(
          showtime: showtime,
          movieTitle: 'X',
          cinemaName: 'C',
          tickets: {TicketType.adulto: 1},
          seats: {'A1'},
          seatMap: map,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(repo.calls, 0);
      expect(store.saved, isEmpty);
    });

    test(
      'CreateReservation guarda el boleto con asientos ordenados y total',
      () async {
        final store = _MemoryTicketStore();
        final t = await CreateReservation(_FakeBookingRepository(), store)(
          showtime: showtime,
          movieTitle: 'Película',
          cinemaName: 'Cine',
          tickets: {TicketType.estudiante: 2, TicketType.nino: 0},
          seats: {'B1', 'A2'},
          seatMap: map,
        );
        expect(t.code, 'CMX-1');
        expect(t.seats, ['A2', 'B1']);
        expect(t.total, 140);
        expect(t.tickets, {TicketType.estudiante: 2});
        expect(t.startsAt, showtime.startsAt);
        expect(store.saved.single.code, 'CMX-1');
      },
    );
  });

  group('aviso de estreno', () {
    final release = DateTime(2026, 12, 10);

    test('se programa un día antes a las 10:00', () {
      expect(
        reminderTimeFor(release, DateTime(2026, 12, 1, 15)),
        DateTime(2026, 12, 9, 10),
      );
    });

    test('si ya pasó la hora del aviso pero no el estreno, avisa ya', () {
      final now = DateTime(2026, 12, 9, 18);
      expect(reminderTimeFor(release, now), now);
    });

    test('no se puede guardar una película ya estrenada', () async {
      expect(reminderTimeFor(release, DateTime(2026, 12, 10, 8)), isNull);
      final movie = UpcomingMovie(
        id: 1,
        title: 'X',
        posterUrl: null,
        releaseDate: release,
      );
      expect(
        const ToggleReminder(_FakeReminders())(
          movie,
          isSaved: false,
          now: DateTime(2026, 12, 11),
        ),
        throwsA(isA<BusinessRuleFailure>()),
      );
    });
  });
}

class _FakeBookingRepository implements BookingRepository {
  int calls = 0;

  @override
  Future<SeatMap> getSeatMap(String showtimeId) => throw UnimplementedError();

  @override
  Future<String> reserve({
    required String showtimeId,
    required List<String> seats,
    required int ticketCount,
  }) async => 'CMX-${++calls}';
}

class _MemoryTicketStore implements TicketStore {
  final saved = <PurchasedTicket>[];

  @override
  Future<void> add(PurchasedTicket ticket) async => saved.add(ticket);

  @override
  Future<List<PurchasedTicket>> all() async => saved.reversed.toList();
}

class _FakeReminders implements ReminderRepository {
  const _FakeReminders();

  @override
  Future<void> remove(int movieId) async {}

  @override
  Future<void> save(UpcomingMovie movie, DateTime at) async {}

  @override
  Future<Set<int>> savedIds() async => {};
}
