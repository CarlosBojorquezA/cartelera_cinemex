# Cartelera Cinemex

Aplicación académica Android desarrollada con Flutter para consultar cartelera
y simular reservaciones. El proyecto se construye incrementalmente; actualmente
contiene únicamente la **Fase 0: base del proyecto**.

## Requisitos

- Flutter 3.47.2 (stable)
- Dart 3.13.2
- Android SDK compatible con la versión de Flutter instalada

## Ejecución

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Para verificar que el artefacto Android puede generarse:

```bash
flutter build apk --debug
```

## Arquitectura

La aplicación sigue una organización feature-first. Cada feature incorporará
solo las capas que tengan una responsabilidad real:

```text
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── routing/
│   └── theme/
├── features/
│   └── home/
│       └── presentation/
├── app.dart
└── main.dart
```

Cuando una feature acceda a datos, la dependencia será:

```text
Presentation → Use case → Repository (contrato) → Repository (implementación)
             → Data source
```

Las entidades de dominio no dependerán de Flutter ni de serialización. No se
crean carpetas o abstracciones anticipadamente: `data`, `domain` y sus contratos
aparecerán cuando exista comportamiento que los necesite.

## Decisiones de la Fase 0

- **Riverpod:** raíz de inyección y manejo de estado mediante `ProviderScope`.
- **go_router:** rutas declaradas en un único punto.
- **Material 3:** tema claro y oscuro centralizado.
- **Errores tipados:** categorías base para red, datos, validación, reglas de
  negocio e imprevistos.
- **Environments diferidos:** no hay endpoints ni variables configurables aún;
  agregar flavors o archivos de entorno en esta fase no resolvería una necesidad.
- **Android únicamente:** el proyecto inicial no genera plataformas que no
  forman parte del alcance.

## Pruebas

`test/app_test.dart` comprueba el arranque dentro de `ProviderScope`, la ruta
inicial y la aplicación del tema. Las pruebas unitarias de reglas de negocio se
agregarán junto con las features que introduzcan dichas reglas.

## Alcance pendiente

No se han implementado películas, ubicación, funciones, reservaciones,
favoritos ni notificaciones. La siguiente fase prevista es **Fase 1: Movies**,
preferentemente con una fuente de datos controlada mientras se evalúa la
disponibilidad y restricciones de una fuente de Cinemex.
