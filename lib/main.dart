import 'package:cartelera_cinemex/app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    // Sin reintentos automáticos: evita pedir permisos o llamar al servidor
    // en bucle; el usuario reintenta con el botón de cada pantalla.
    ProviderScope(retry: (_, _) => null, child: const CinemexApp()),
  );
}
