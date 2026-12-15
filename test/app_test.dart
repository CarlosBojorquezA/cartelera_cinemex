import 'package:cartelera_cinemex/app.dart';
import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';
import 'package:cartelera_cinemex/features/booking/presentation/booking_providers.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/domain/movie_repository.dart';
import 'package:cartelera_cinemex/features/movies/presentation/movie_providers.dart';
import 'package:cartelera_cinemex/features/upcoming/domain/upcoming.dart';
import 'package:cartelera_cinemex/features/upcoming/presentation/upcoming_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _culiacan = GeoPoint(24.8091, -107.3940);

class _FakeMovies implements MovieRepository {
  @override
  Future<List<Cinema>> getCinemas() async => const [
    Cinema(
      id: 'cul',
      name: 'Cinemex Prueba',
      city: 'Culiacán',
      location: _culiacan,
    ),
  ];

  @override
  Future<List<Movie>> getNowPlaying() async => const [
    Movie(
      id: 1,
      title: 'Película Cercana',
      posterUrl: null,
      cinemaIds: {'cul'},
    ),
    Movie(id: 2, title: 'Película Lejana', posterUrl: null, cinemaIds: {'x'}),
  ];

  @override
  Future<MovieDetail> getMovieDetail(int id) async => const MovieDetail(
    id: 1,
    title: 'Película Cercana',
    englishTitle: 'Nearby Movie',
    overview: 'Una sinopsis.',
    posterUrl: null,
    backdropUrl: null,
    trailerYoutubeKey: null,
    runtimeMinutes: 100,
  );

  @override
  Future<List<Showtime>> getShowtimes(int movieId, List<String> ids) async => [
    Showtime(
      id: 's1',
      movieId: 1,
      cinemaId: 'cul',
      startsAt: DateTime.now().add(const Duration(hours: 2)),
      format: '2D',
    ),
  ];
}

class _FakeLocation implements LocationService {
  _FakeLocation({this.fail = false});

  final bool fail;

  @override
  Future<GeoPoint> currentLocation() async =>
      fail ? throw const LocationFailure('Sin permiso') : _culiacan;
}

class _FakeBooking implements BookingRepository {
  @override
  Future<SeatMap> getSeatMap(String showtimeId) async =>
      const SeatMap(rows: ['A'], seatsPerRow: 4, occupied: {'A1'});

  @override
  Future<String> reserve({
    required String showtimeId,
    required List<String> seats,
    required int ticketCount,
  }) async => 'CMX-TEST';
}

class _FakeUpcoming implements UpcomingRepository {
  @override
  Future<List<UpcomingMovie>> getUpcoming() async => [
    UpcomingMovie(
      id: 1,
      title: 'Estreno Próximo',
      posterUrl: null,
      releaseDate: DateTime.now().add(const Duration(days: 10)),
    ),
  ];
}

class _FakeReminders implements ReminderRepository {
  @override
  Future<Set<int>> savedIds() async => {};

  @override
  Future<void> save(UpcomingMovie movie, DateTime at) async {}

  @override
  Future<void> remove(int movieId) async {}
}

class _MemoryTicketStore implements TicketStore {
  final _saved = <PurchasedTicket>[];

  @override
  Future<void> add(PurchasedTicket ticket) async => _saved.add(ticket);

  @override
  Future<List<PurchasedTicket>> all() async => _saved.reversed.toList();
}

Widget _app({bool locationFails = false}) => ProviderScope(
  retry: (_, _) => null,
  overrides: [
    movieRepositoryProvider.overrideWithValue(_FakeMovies()),
    locationServiceProvider.overrideWithValue(
      _FakeLocation(fail: locationFails),
    ),
    bookingRepositoryProvider.overrideWithValue(_FakeBooking()),
    ticketStoreProvider.overrideWithValue(_MemoryTicketStore()),
    upcomingRepositoryProvider.overrideWithValue(_FakeUpcoming()),
    reminderRepositoryProvider.overrideWithValue(_FakeReminders()),
  ],
  child: const CinemexApp(),
);

void main() {
  testWidgets('la cartelera muestra solo películas de cines cercanos', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('PELÍCULA CERCANA'), findsWidgets);
    expect(find.text('PELÍCULA LEJANA'), findsNothing);
    expect(find.textContaining('Cinemex Prueba'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
  });

  testWidgets('sin permiso de ubicación ofrece una ciudad de respaldo', (
    tester,
  ) async {
    await tester.pumpWidget(_app(locationFails: true));
    await tester.pumpAndSettle();

    expect(find.text('Sin permiso'), findsOneWidget);
    await tester.tap(find.text('Usar Culiacán'));
    await tester.pumpAndSettle();
    expect(find.text('PELÍCULA CERCANA'), findsWidgets);
  });

  testWidgets('flujo: detalle → horario → boletos → asiento → pagar', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.tap(
      find
          .ancestor(
            of: find.text('PELÍCULA CERCANA'),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Título en inglés: Nearby Movie'), findsOneWidget);
    expect(find.text('Una sinopsis.'), findsOneWidget);

    // El chip queda bajo la barra fija en la pantalla de prueba; se acciona
    // directamente.
    tester
        .widget<InkWell>(
          find
              .ancestor(of: find.text('2D'), matching: find.byType(InkWell))
              .first,
        )
        .onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Comprar boletos'), findsOneWidget);

    await tester.tap(find.byTooltip('Agregar Niño'));
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const Key('total')),
        matching: find.text('\$65'),
      ),
      findsOneWidget,
    );

    final seat = find.bySemanticsLabel('Asiento A2, disponible');
    await tester.scrollUntilVisible(
      seat,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(seat);
    await tester.pump();
    await tester.tap(find.text('Pagar'));
    await tester.pumpAndSettle();

    expect(find.text('¡Compra realizada!'), findsOneWidget);
    expect(find.textContaining('CMX-TEST'), findsOneWidget);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    expect(find.text('Cines cerca de ti'), findsOneWidget);
    expect(find.textContaining('Pago simulado realizado'), findsOneWidget);

    // El boleto aparece en "Tus boletos" con su detalle.
    await tester.tap(find.text('Boletos'));
    await tester.pumpAndSettle();
    expect(find.text('PELÍCULA CERCANA'), findsWidgets);
    expect(find.text('CMX-TEST'), findsOneWidget);
    expect(find.text('A2'), findsOneWidget);
    expect(find.text('1 Niño'), findsOneWidget);
  });

  testWidgets('tocar un estreno abre su detalle', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estrenos'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Estreno Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Título en inglés: Nearby Movie'), findsOneWidget);
  });

  testWidgets('sin compras, "Tus boletos" muestra el estado vacío', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boletos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aún no tienes boletos'), findsOneWidget);
  });
}
