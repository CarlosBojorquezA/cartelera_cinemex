import 'package:cartelera_cinemex/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('inicia con el tema y la ruta principal', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CinemexApp()));
    await tester.pumpAndSettle();

    expect(find.text('Cartelera Cinemex'), findsOneWidget);
    expect(find.text('Base del proyecto lista'), findsOneWidget);
    expect(find.byIcon(Icons.local_movies_outlined), findsOneWidget);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.routerConfig, isNotNull);
    expect(app.theme?.useMaterial3, isTrue);
  });
}
