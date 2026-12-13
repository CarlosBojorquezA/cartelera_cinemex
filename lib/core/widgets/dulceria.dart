import 'package:cartelera_cinemex/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Franja de rayas de cubeta de palomitas. Se usa una sola vez (inicio).
class StripeBand extends StatelessWidget implements PreferredSizeWidget {
  const StripeBand({super.key, this.height = 6});

  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.fromHeight(height),
        // En claro, el blanco va un paso más oscuro que el fondo para leerse.
        painter: _StripePainter(
          scheme.primary,
          scheme.brightness == Brightness.dark
              ? const Color(0xFFFFF8F0)
              : scheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter(this.red, this.white);

  final Color red;
  final Color white;

  @override
  void paint(Canvas canvas, Size size) {
    const stripe = 14.0;
    canvas.drawRect(Offset.zero & size, Paint()..color = white);
    final paint = Paint()..color = red;
    for (var x = 0.0; x < size.width; x += stripe * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, stripe, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) =>
      old.red != red || old.white != white;
}

/// Línea de tablero de dulcería: concepto · · · · · precio.
class PriceLine extends StatelessWidget {
  const PriceLine({
    super.key,
    required this.label,
    required this.value,
    this.style,
  });

  final Widget label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effective = (style ?? theme.textTheme.titleMedium)?.copyWith(
      fontFeatures: AppTheme.tabular,
    );
    final size = effective?.fontSize ?? 16;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        DefaultTextStyle.merge(style: effective, child: label),
        Expanded(
          // Los puntos se apoyan cerca de la línea base del texto.
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, 0, 8, size * 0.32),
            child: SizedBox(
              height: 2,
              child: CustomPaint(
                painter: _DotsPainter(theme.colorScheme.outline),
              ),
            ),
          ),
        ),
        Text(value, style: effective),
      ],
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 1.0; x < size.width; x += 6) {
      canvas.drawCircle(Offset(x, size.height / 2), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}
