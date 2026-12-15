import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/routing/app_router.dart';
import 'package:cartelera_cinemex/core/theme/app_theme.dart';
import 'package:cartelera_cinemex/core/utils/date_format.dart';
import 'package:cartelera_cinemex/core/widgets/async_states.dart';
import 'package:cartelera_cinemex/features/upcoming/domain/upcoming.dart';
import 'package:cartelera_cinemex/features/upcoming/presentation/upcoming_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UpcomingTab extends ConsumerWidget {
  const UpcomingTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingProvider);
    return upcoming.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: userMessage(error),
        onRetry: () => ref.invalidate(upcomingProvider),
      ),
      data: (movies) => movies.isEmpty
          ? const MessageView(
              icon: Icons.event_busy,
              message: 'No hay próximos estrenos por ahora.',
            )
          : RefreshIndicator(
              onRefresh: () => ref.refresh(upcomingProvider.future),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                itemCount: movies.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => i == 0
                    ? const _Intro()
                    : _UpcomingCard(movie: movies[i - 1]),
              ),
            ),
    );
  }
}

// Widget propio: lee el tema con su contexto y se repinta al cambiar
// claro/oscuro (el contexto del itemBuilder no lo hace).
class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Text(
        'Toca la campana y te avisamos un día antes del estreno, aunque la '
        'app esté cerrada.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _UpcomingCard extends ConsumerWidget {
  const _UpcomingCard({required this.movie});

  final UpcomingMovie movie;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ref.read(remindersProvider.notifier).toggle(movie);
      final at = reminderTimeFor(movie.releaseDate, DateTime.now());
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            saved
                ? 'Te avisaremos el ${formatDate(at!)} a las ${formatTime(at)}.'
                : 'Recordatorio eliminado.',
          ),
        ),
      );
    } on AppFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminders = ref.watch(remindersProvider);
    final saved = reminders.value?.contains(movie.id) ?? false;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final daysLeft = movie.releaseDate
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    return Card(
      child: InkWell(
        // Mismo detalle que en Cartelera (sin funciones hasta el estreno).
        onTap: () => context.pushNamed(
          AppRoute.movie.name,
          pathParameters: {'id': '${movie.id}'},
        ),
        child: Row(
          children: [
            SizedBox(
              width: 84,
              height: 126,
              child: PosterImage(url: movie.posterUrl, title: movie.title),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(movie.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    formatDate(movie.releaseDate, withYear: true),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    daysLeft == 1 ? 'Mañana' : 'En $daysLeft días',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.tertiary,
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: saved ? 'Quitar recordatorio' : 'Avisarme del estreno',
                isSelected: saved,
                style: IconButton.styleFrom(
                  backgroundColor: saved
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.surfaceContainerHigh,
                  foregroundColor: saved
                      ? theme.colorScheme.onSecondary
                      : theme.colorScheme.onSurface,
                ),
                onPressed: reminders.isLoading
                    ? null
                    : () => _toggle(context, ref),
                icon: const Icon(Icons.notifications_none),
                selectedIcon: const Icon(Icons.notifications_active),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
