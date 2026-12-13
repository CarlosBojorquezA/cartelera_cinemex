import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/routing/app_router.dart';
import 'package:cartelera_cinemex/core/theme/app_theme.dart';
import 'package:cartelera_cinemex/core/utils/date_format.dart';
import 'package:cartelera_cinemex/core/widgets/async_states.dart';
import 'package:cartelera_cinemex/features/booking/presentation/booking_page.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/presentation/movie_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailPage extends ConsumerWidget {
  const MovieDetailPage({super.key, required this.movieId});

  final int movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(movieDetailProvider(movieId));
    return detail.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: userMessage(error),
          onRetry: () => ref.invalidate(movieDetailProvider(movieId)),
        ),
      ),
      data: (movie) => Scaffold(body: _DetailBody(movie: movie)),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.movie});

  final MovieDetail movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = movie.backdropUrl ?? movie.posterUrl;
    return CustomScrollView(
      slivers: [
        // Sin imagen, la barra roja normal: evita repetir el título.
        if (imageUrl == null)
          const SliverAppBar(pinned: true)
        else
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'poster-${movie.id}',
                child: PosterImage(url: imageUrl, title: movie.title),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          sliver: SliverList.list(
            children: [
              Text(
                movie.title.toUpperCase(),
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Título en inglés: ${movie.englishTitle}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (movie.runtimeMinutes != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Duración: ${movie.runtimeMinutes} min',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                movie.overview.isEmpty
                    ? 'Sinopsis no disponible.'
                    : movie.overview,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 28),
              Text('Horarios', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              _Showtimes(movieId: movie.id, movieTitle: movie.title),
              const SizedBox(height: 28),
              Text('Tráiler', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              _Trailer(youtubeKey: movie.trailerYoutubeKey),
            ],
          ),
        ),
      ],
    );
  }
}

class _Trailer extends StatelessWidget {
  const _Trailer({required this.youtubeKey});

  final String? youtubeKey;

  Future<void> _open(BuildContext context) async {
    final ok = await launchUrl(
      Uri.parse('https://www.youtube.com/watch?v=$youtubeKey'),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el tráiler.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (youtubeKey == null) {
      return const Text('Tráiler no disponible.');
    }
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: () => _open(context),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://img.youtube.com/vi/$youtubeKey/hqdefault.jpg',
                fit: BoxFit.cover,
                semanticLabel: 'Ver tráiler en YouTube',
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: scheme.surfaceContainerHigh),
              ),
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 40,
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Showtimes extends ConsumerStatefulWidget {
  const _Showtimes({required this.movieId, required this.movieTitle});

  final int movieId;
  final String movieTitle;

  @override
  ConsumerState<_Showtimes> createState() => _ShowtimesState();
}

class _ShowtimesState extends ConsumerState<_Showtimes> {
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final showtimes = ref.watch(showtimesProvider(widget.movieId));
    final catalog = ref.watch(nearbyCatalogProvider).value;
    return showtimes.when(
      loading: () =>
          const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
      error: (error, _) => ErrorView(
        message: userMessage(error),
        onRetry: () => ref.invalidate(showtimesProvider(widget.movieId)),
      ),
      data: (list) {
        if (list.isEmpty || catalog == null) {
          return const Text('No hay funciones disponibles en cines cercanos.');
        }
        final days = <DateTime>{
          for (final s in list)
            DateTime(s.startsAt.year, s.startsAt.month, s.startsAt.day),
        }.toList();
        final day = days.contains(_selectedDay) ? _selectedDay! : days.first;
        final ofDay = list.where(
          (s) =>
              s.startsAt.year == day.year &&
              s.startsAt.month == day.month &&
              s.startsAt.day == day.day,
        );
        final byCinema = <String, List<Showtime>>{};
        for (final s in ofDay) {
          byCinema.putIfAbsent(s.cinemaId, () => []).add(s);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final d in days)
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(formatDay(d)),
                    selected: d == day,
                    onSelected: (_) => setState(() => _selectedDay = d),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            for (final entry in byCinema.entries)
              _CinemaShowtimes(
                cinemaName: catalog.cinemaById(entry.key)?.name ?? entry.key,
                showtimes: entry.value,
                movieTitle: widget.movieTitle,
              ),
          ],
        );
      },
    );
  }
}

/// Horario como letrero de mostrador: hora grande, formato abajo.
class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.showtime, required this.onTap});

  final Showtime showtime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final premium = showtime.format != '2D';
    return Semantics(
      button: true,
      label: 'Función ${formatTime(showtime.startsAt)}, ${showtime.format}',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            width: 82,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                children: [
                  Text(
                    formatTime(showtime.startsAt),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    showtime.format,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: premium
                          ? scheme.tertiary
                          : scheme.onSurfaceVariant,
                      fontWeight: premium ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CinemaShowtimes extends StatelessWidget {
  const _CinemaShowtimes({
    required this.cinemaName,
    required this.showtimes,
    required this.movieTitle,
  });

  final String cinemaName;
  final List<Showtime> showtimes;
  final String movieTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.place, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(cinemaName, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in showtimes)
                _TimeTile(
                  showtime: s,
                  onTap: () => context.pushNamed(
                    AppRoute.booking.name,
                    extra: BookingArgs(
                      showtime: s,
                      movieTitle: movieTitle,
                      cinemaName: cinemaName,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
