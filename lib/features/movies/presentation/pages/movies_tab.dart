import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/core/routing/app_router.dart';
import 'package:cartelera_cinemex/core/widgets/async_states.dart';
import 'package:cartelera_cinemex/core/widgets/dulceria.dart';
import 'package:cartelera_cinemex/features/movies/domain/entities.dart';
import 'package:cartelera_cinemex/features/movies/domain/proximity.dart';
import 'package:cartelera_cinemex/features/movies/presentation/movie_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Ubicación de respaldo (Culiacán) si no se concede el GPS.
const _fallbackLocation = GeoPoint(24.8091, -107.3940);

class MoviesTab extends ConsumerWidget {
  const MoviesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(nearbyCatalogProvider);
    return catalog.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: userMessage(error),
        onRetry: () {
          ref.invalidate(userLocationProvider);
          ref.invalidate(nearbyCatalogProvider);
        },
        extraActions: [
          if (error is LocationFailure)
            OutlinedButton(
              onPressed: () => ref
                  .read(manualLocationProvider.notifier)
                  .set(_fallbackLocation),
              child: const Text('Usar Culiacán'),
            ),
        ],
      ),
      data: (catalog) => RefreshIndicator(
        onRefresh: () => ref.refresh(nearbyCatalogProvider.future),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _NearbyHeader(catalog)),
            if (catalog.movies.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: MessageView(
                  icon: Icons.movie_filter_outlined,
                  message: 'No hay películas en los cines cercanos.',
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'En cartelera · ${catalog.movies.length}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    childAspectRatio: 0.54,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 18,
                  ),
                  itemCount: catalog.movies.length,
                  itemBuilder: (context, i) =>
                      _MovieCard(movie: catalog.movies[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NearbyHeader extends StatelessWidget {
  const _NearbyHeader(this.catalog);

  final NearbyCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      color: scheme.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Cines cerca de ti', style: theme.textTheme.titleLarge),
          ),
          if (catalog.outsideCoverage)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                'No hay cines a menos de ${nearbyRadiusKm.round()} km; '
                'te mostramos los más cercanos.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 10),
          // Cada cine como línea del tablero: nombre · · · distancia.
          for (final c in catalog.cinemas)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 20, 4),
              child: Row(
                children: [
                  Icon(Icons.place, size: 20, color: scheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: PriceLine(
                      label: Text(c.cinema.name),
                      value: '${c.distanceKm.toStringAsFixed(1)} km',
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Text(
              'Cines, horarios y precios simulados.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieCard extends StatelessWidget {
  const _MovieCard({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: movie.title,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.pushNamed(
          AppRoute.movie.name,
          pathParameters: {'id': '${movie.id}'},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                tag: 'poster-${movie.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: PosterImage(url: movie.posterUrl, title: movie.title),
                ),
              ),
            ),
            // Sin póster, el letrero ya muestra el título: no repetirlo.
            if (movie.posterUrl != null) ...[
              const SizedBox(height: 10),
              Text(
                movie.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(height: 1.15),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
