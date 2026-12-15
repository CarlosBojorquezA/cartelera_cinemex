import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/utils/date_format.dart';
import 'package:cartelera_cinemex/core/widgets/async_states.dart';
import 'package:cartelera_cinemex/core/widgets/dulceria.dart';
import 'package:cartelera_cinemex/features/booking/domain/booking.dart';
import 'package:cartelera_cinemex/features/booking/presentation/booking_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TicketsTab extends ConsumerWidget {
  const TicketsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(purchasedTicketsProvider);
    return tickets.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: userMessage(error),
        onRetry: () => ref.invalidate(purchasedTicketsProvider),
      ),
      data: (list) => list.isEmpty
          ? const MessageView(
              icon: Icons.confirmation_number_outlined,
              message: 'Aún no tienes boletos.\nCompra uno desde Cartelera.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _TicketCard(ticket: list[i]),
            ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});

  final PurchasedTicket ticket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final past = ticket.startsAt.isBefore(DateTime.now());
    final detail = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    ticket.movieTitle.toUpperCase(),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (past)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, top: 2),
                    child: Text('Función pasada', style: detail),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(ticket.cinemaName, style: detail),
            const SizedBox(height: 12),
            PriceLine(
              label: const Text('FUNCIÓN'),
              value:
                  '${formatDay(ticket.startsAt)} '
                  '${formatTime(ticket.startsAt)} · ${ticket.format}',
            ),
            PriceLine(
              label: const Text('ASIENTOS'),
              value: ticket.seats.join(', '),
            ),
            PriceLine(label: const Text('CÓDIGO'), value: ticket.code),
            const SizedBox(height: 4),
            Text(
              [
                for (final e in ticket.tickets.entries)
                  '${e.value} ${e.key.label}',
              ].join(' · '),
              style: detail,
            ),
            const SizedBox(height: 6),
            PriceLine(
              label: const Text('TOTAL'),
              value: '\$${ticket.total}',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Comprado el ${formatDate(ticket.purchasedAt, withYear: true)} '
              'a las ${formatTime(ticket.purchasedAt)} · compra simulada',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
