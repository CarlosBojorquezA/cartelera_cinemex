import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/routing/app_router.dart';
import 'package:cartelera_cinemex/core/theme/app_theme.dart';
import 'package:cartelera_cinemex/core/utils/date_format.dart';
import 'package:cartelera_cinemex/core/widgets/async_states.dart';
import 'package:cartelera_cinemex/core/widgets/dulceria.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';
import 'package:cartelera_cinemex/features/booking/presentation/booking_providers.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BookingArgs {
  const BookingArgs({
    required this.showtime,
    required this.movieTitle,
    required this.cinemaName,
  });

  final Showtime showtime;
  final String movieTitle;
  final String cinemaName;
}

class BookingPage extends ConsumerStatefulWidget {
  const BookingPage({super.key, required this.args});

  final BookingArgs args;

  @override
  ConsumerState<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends ConsumerState<BookingPage> {
  final _tickets = {for (final t in TicketType.values) t: 0};
  final _seats = <String>{};
  var _submitting = false;

  Showtime get _showtime => widget.args.showtime;

  void _toggleSeat(String seat, SeatMap map) {
    if (map.occupied.contains(seat)) return;
    setState(() {
      if (!_seats.remove(seat)) {
        if (_seats.length >= ticketCount(_tickets)) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Agrega otro boleto para elegir más asientos.'),
              ),
            );
          return;
        }
        _seats.add(seat);
      }
    });
  }

  Future<void> _buy(SeatMap map) async {
    setState(() => _submitting = true);
    try {
      final reservation = await ref.read(createReservationProvider)(
        showtime: _showtime,
        movieTitle: widget.args.movieTitle,
        cinemaName: widget.args.cinemaName,
        tickets: _tickets,
        seats: _seats,
        seatMap: map,
      );
      ref.invalidate(purchasedTicketsProvider);
      if (!mounted) return;
      setState(() => _submitting = false);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(
            Icons.check_circle,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: const Text('¡Compra realizada!'),
          // Comprobante como tablero de dulcería.
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.args.movieTitle.toUpperCase(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(widget.args.cinemaName),
              const SizedBox(height: 14),
              PriceLine(label: const Text('CÓDIGO'), value: reservation.code),
              PriceLine(
                label: const Text('FUNCIÓN'),
                value:
                    '${formatDay(_showtime.startsAt)} '
                    '${formatTime(_showtime.startsAt)}',
              ),
              PriceLine(
                label: const Text('ASIENTOS'),
                value: reservation.seats.join(', '),
              ),
              const SizedBox(height: 6),
              PriceLine(
                label: const Text('TOTAL'),
                value: '\$${reservation.total}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              Text(
                'Compra simulada: no se realizó ningún cargo.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Listo'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      // El messenger de la app sobrevive a la navegación: el aviso se ve en inicio.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pago simulado realizado. Tu boleto está en «Tus boletos».',
          ),
        ),
      );
      context.goNamed(AppRoute.home.name);
    } on AppFailure catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
      if (e is BusinessRuleFailure) {
        // Alguien más tomó un asiento: refrescar el mapa.
        _seats.clear();
        ref.invalidate(seatMapProvider(_showtime.id));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final seatMap = ref.watch(seatMapProvider(_showtime.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Comprar boletos')),
      body: seatMap.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          message: userMessage(error),
          onRetry: () => ref.invalidate(seatMapProvider(_showtime.id)),
        ),
        data: (map) => _buildContent(map),
      ),
    );
  }

  Widget _buildContent(SeatMap map) {
    final theme = Theme.of(context);
    final failure = validateBooking(
      tickets: _tickets,
      seats: _seats,
      seatMap: map,
    );
    final total = totalPrice(_tickets, _showtime.format);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // Resumen de la función.
              Container(
                color: scheme.surfaceContainerLow,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.args.movieTitle.toUpperCase(),
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.args.cinemaName}\n'
                      '${formatDay(_showtime.startsAt)} · '
                      '${formatTime(_showtime.startsAt)} · ${_showtime.format}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Text('Boletos', style: theme.textTheme.titleLarge),
              ),
              // Tablero de precios, como el menú de la dulcería.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        for (final type in TicketType.values)
                          _TicketRow(
                            type: type,
                            price: unitPrice(type, _showtime.format),
                            count: _tickets[type]!,
                            canAdd:
                                ticketCount(_tickets) <
                                TicketPrices.maxTicketsPerPurchase,
                            onChanged: (n) =>
                                setState(() => _tickets[type] = n),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_showtime.format != '2D')
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Text(
                    'Incluye cargo por función ${_showtime.format}.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Text('Asientos', style: theme.textTheme.titleLarge),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _SeatGrid(
                  map: map,
                  selected: _seats,
                  onTap: (s) => _toggleSeat(s, map),
                ),
              ),
            ],
          ),
        ),
        Material(
          elevation: 6,
          color: scheme.surfaceContainer,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KeyedSubtree(
                    key: const Key('total'),
                    child: PriceLine(
                      label: const Text('TOTAL'),
                      value: '\$$total',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    failure?.message ??
                        'Asientos: ${(_seats.toList()..sort()).join(', ')} · '
                            'compra simulada, sin cargo real.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: failure == null && !_submitting
                        ? () => _buy(map)
                        : null,
                    icon: _submitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.confirmation_number_outlined),
                    label: const Text('Pagar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({
    required this.type,
    required this.price,
    required this.count,
    required this.canAdd,
    required this.onChanged,
  });

  final TicketType type;
  final int price;
  final int count;
  final bool canAdd;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 4),
      child: Row(
        children: [
          Expanded(
            child: PriceLine(
              label: Text(type.label.toUpperCase()),
              value: '\$$price',
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Quitar ${type.label}',
            onPressed: count > 0 ? () => onChanged(count - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 22,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: AppTheme.tabular,
                color: count > 0
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Agregar ${type.label}',
            onPressed: canAdd ? () => onChanged(count + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

class _SeatGrid extends StatelessWidget {
  const _SeatGrid({
    required this.map,
    required this.selected,
    required this.onTap,
  });

  final SeatMap map;
  final Set<String> selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rowLabel = theme.textTheme.labelLarge?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    Widget legend(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(6),
              bottom: Radius.circular(3),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: theme.textTheme.bodySmall),
      ],
    );
    final aisleAfter = map.seatsPerRow ~/ 2;

    return Column(
      children: [
        // Pantalla: arco suave en rojo.
        Container(
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 16),
          child: Text(
            'PANTALLA',
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 3,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        // Pellizcar para ampliar: los asientos quedan chicos en un teléfono.
        InteractiveViewer(
          minScale: 1,
          maxScale: 2.5,
          child: FittedBox(
            child: Column(
              children: [
                for (final row in map.rows)
                  Row(
                    children: [
                      SizedBox(width: 22, child: Text(row, style: rowLabel)),
                      for (var n = 1; n <= map.seatsPerRow; n++) ...[
                        if (n == aisleAfter + 1) const SizedBox(width: 14),
                        _Seat(
                          code: '$row$n',
                          occupied: map.occupied.contains('$row$n'),
                          selected: selected.contains('$row$n'),
                          onTap: onTap,
                        ),
                      ],
                      SizedBox(
                        width: 22,
                        child: Text(
                          row,
                          style: rowLabel,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 18,
          runSpacing: 8,
          children: [
            legend(scheme.surfaceContainerHighest, 'Disponible'),
            legend(scheme.secondary, 'Tu asiento'),
            legend(scheme.surfaceContainerLow, 'Ocupado'),
          ],
        ),
      ],
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.code,
    required this.occupied,
    required this.selected,
    required this.onTap,
  });

  final String code;
  final bool occupied;
  final bool selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = occupied
        ? scheme.surfaceContainerLow
        : selected
        ? scheme.secondary
        : scheme.surfaceContainerHighest;
    const shape = BorderRadius.vertical(
      top: Radius.circular(10),
      bottom: Radius.circular(4),
    );
    return Semantics(
      label:
          'Asiento $code, ${occupied
              ? 'ocupado'
              : selected
              ? 'seleccionado'
              : 'disponible'}',
      button: !occupied,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: InkWell(
          onTap: occupied ? null : () => onTap(code),
          borderRadius: shape,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, borderRadius: shape),
            child: occupied
                ? Icon(Icons.close, size: 14, color: scheme.outlineVariant)
                : selected
                ? Text(
                    code.substring(1),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
