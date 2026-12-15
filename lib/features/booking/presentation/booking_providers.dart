import 'package:cartelera_cinemex/core/network/api_client.dart';
import 'package:cartelera_cinemex/features/booking/data/booking_repository_impl.dart';
import 'package:cartelera_cinemex/features/booking/data/local_ticket_store.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepositoryImpl(ref.watch(apiClientProvider)),
);

final ticketStoreProvider = Provider<TicketStore>((ref) => LocalTicketStore());

final createReservationProvider = Provider<CreateReservation>(
  (ref) => CreateReservation(
    ref.watch(bookingRepositoryProvider),
    ref.watch(ticketStoreProvider),
  ),
);

// autoDispose: el mapa se vuelve a pedir cada vez que se abre la compra.
final seatMapProvider = FutureProvider.autoDispose.family<SeatMap, String>(
  (ref, showtimeId) =>
      ref.watch(bookingRepositoryProvider).getSeatMap(showtimeId),
);

/// Boletos comprados; se invalida tras cada compra.
final purchasedTicketsProvider = FutureProvider<List<PurchasedTicket>>(
  (ref) => ref.watch(ticketStoreProvider).all(),
);
