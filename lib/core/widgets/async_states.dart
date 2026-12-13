import 'package:flutter/material.dart';

/// Vistas compartidas para los estados loading / empty / error.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.message,
    this.actions = const [],
  });

  final IconData icon;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    required this.onRetry,
    this.extraActions = const [],
  });

  final String message;
  final VoidCallback onRetry;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.error_outline,
    message: message,
    actions: [
      FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: const Text('Reintentar'),
      ),
      ...extraActions,
    ],
  );
}

/// Póster con marcador de posición cuando no hay imagen.
class PosterImage extends StatelessWidget {
  const PosterImage({super.key, required this.url, required this.title});

  final String? url;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Sin póster: tarjeta de título, como el letrero del producto en el menú.
    final placeholder = ExcludeSemantics(
      child: ColoredBox(
        color: scheme.surfaceContainerHigh,
        // Póster pequeño: solo el ícono (el título ya va al lado).
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth < 120
              ? Center(
                  child: Icon(
                    Icons.local_movies_outlined,
                    size: 32,
                    color: scheme.primary,
                  ),
                )
              : _titleCard(theme, scheme),
        ),
      ),
    );
    if (url == null) return placeholder;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      semanticLabel: 'Póster de $title',
      errorBuilder: (_, _, _) => placeholder,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : ColoredBox(color: scheme.surfaceContainer),
    );
  }

  Widget _titleCard(ThemeData theme, ColorScheme scheme) => Padding(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Spacer(),
        Text(
          title.toUpperCase(),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: scheme.onSurface,
          ),
        ),
      ],
    ),
  );
}
