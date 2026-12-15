# Instrucciones para agentes

## Objetivo y prioridades

Este es un proyecto académico Flutter Android para consultar la cartelera de
Cinemex y simular reservaciones. Prioriza, en este orden:

1. Correctitud.
2. Arquitectura.
3. Mantenibilidad.
4. Simplicidad.
5. UI.

No hagas *vibe coding*, no optimices prematuramente y no adelantes fases que el
usuario no haya solicitado explícitamente.

## Flujo de trabajo obligatorio

- Inspecciona el código existente antes de proponer o modificar.
- Antes de un cambio estructural importante explica: problema, archivos,
  decisión arquitectónica e impacto.
- Limita cada cambio a la fase y solicitud actuales.
- Mantén el proyecto funcional al terminar cada incremento.
- No hagas refactors ni modificaciones no relacionadas.
- Ejecuta formato, `flutter analyze` y pruebas relevantes.
- Informa errores, bloqueos y trabajo pendiente; no ocultes fallos.
- No avances automáticamente a la siguiente fase.
- **Documenta todo cambio en el registro de este archivo antes de terminar.**
  Esto incluye código, configuración, dependencias, pruebas y documentación.
- Cada entrada debe indicar fecha, fase, resumen, archivos relevantes,
  validaciones ejecutadas y pendientes. No declares terminado un trabajo sin
  agregar o actualizar su entrada.

## Arquitectura

- Usa organización **feature-first**.
- Dentro de cada feature crea `data`, `domain` y `presentation` únicamente
  cuando tengan responsabilidades reales. No crees carpetas o archivos vacíos.
- Flujo esperado cuando exista acceso a datos:
  `Presentation → Use case → Repository contract → Repository implementation → Data source`.
- La UI nunca accede directamente a HTTP, Firebase, SQLite ni otras fuentes.
- Las entidades de dominio son Dart puro: sin Flutter, JSON ni infraestructura.
- Los modelos de `data` se encargan de serialización y conversión.
- Aplica SOLID solo cuando resuelva un problema concreto. Evita factories,
  servicios, wrappers y abstracciones sin valor.

## Estado, dependencias y navegación

- Usa Riverpod; la raíz de inyección es `ProviderScope`.
- Representa explícitamente `loading`, `success`, `empty` y `error`.
- No uses estado global mutable, variables estáticas como estado, lógica de
  negocio en widgets ni solicitudes de red dentro de `build()`.
- Las implementaciones deben poder reemplazarse mediante providers o contratos.
- Centraliza rutas en `core/routing`; no disperses navegación arbitrariamente.
- Las pantallas reciben solo los datos que necesitan.

## Datos, seguridad y errores

- No asumas que Cinemex ofrece una API pública oficial. Investiga restricciones
  antes de integrar una fuente real.
- No implementes scraping frágil sin evaluación y aprobación.
- No incluyas secretos, API keys ni credenciales en Flutter o en el repositorio.
- Distingue cuando corresponda errores de red, datos, validación, reglas de
  negocio e inesperados.
- No uses `catch (_) {}` ni silencios equivalentes.
- Muestra mensajes comprensibles al usuario y conserva la causa técnica para
  diagnóstico.

## Reglas de negocio

- Mantén fuera de widgets las reglas de ubicación, proximidad, favoritos,
  reservación, selección de asientos, precios y notificaciones.
- Centraliza precios y configuraciones modificables.
- Una reservación debe validar cine, función, boletos, asientos y total.
- No permitas asientos ocupados, duplicados ni cantidades inválidas.
- Programa el aviso de estreno para `releaseDate - 1 día`.
- Prefiere notificación local programada si satisface el requisito; no agregues
  Firebase Cloud Messaging sin una necesidad demostrada.

## UI

- Usa el tema centralizado y Material 3.
- Evita repetir colores, estilos y espaciados que pertenezcan al sistema visual.
- Crea componentes reutilizables solo cuando exista repetición real.
- Toda pantalla con datos externos contempla loading, success, empty y error.
- Diseña UI responsive, accesible, consistente e intuitiva.

## Pruebas y paquetes

- Prueba comportamiento y reglas relevantes, no cobertura artificial.
- Prioriza unit tests para precios, reservación, asientos, proximidad,
  favoritos y fechas de notificación.
- Agrega widget tests para estados y componentes importantes.
- Agrega integration tests cuando los flujos sean estables.
- Antes de agregar un paquete, comprueba necesidad, mantenimiento y ausencia de
  una solución sencilla en Flutter/Dart. Explica brevemente por qué se agrega.
- Evita dependencias redundantes.

## Estado actual

- Fases 0 a 5 implementadas: cartelera por cercanía, horarios, detalle con
  tráiler, compra simulada con asientos y aviso de estreno.
- Fuente de datos: backend propio en `backend/` (Node, sin dependencias).
  Películas reales desde TMDB si hay `TMDB_API_KEY`; cines, funciones, asientos
  y compras simulados. No se hace scraping de Cinemex.
- Consulta `README.md` para estructura, comandos y decisiones vigentes.
## Registro de cambios

### 2026-11-19 — Fase 0: Project Foundation

- Resumen: se creó el proyecto Flutter Android y la base feature-first con
  Riverpod, routing centralizado, tema Material 3 y errores tipados.
- Archivos relevantes: `lib/`, `test/app_test.dart`, `pubspec.yaml`,
  `analysis_options.yaml`, `README.md` y configuración Android.
- Validación: `dart format`, `flutter analyze` sin problemas y `flutter test`
  con todas las pruebas aprobadas.
- Pendiente: el APK no pudo generarse porque el equipo no tiene Android SDK
  instalado o configurado.

### 2026-11-19 — Reglas persistentes para agentes

- Resumen: se creó este archivo con las reglas arquitectónicas, de alcance,
  calidad y documentación obligatoria del proyecto.
- Archivos relevantes: `AGENTS.md`.
- Validación: revisión manual de consistencia con los requisitos del proyecto.
- Pendiente: ninguno.

### 2026-11-30 — Fases 1 a 5: proyecto completo

- Resumen: backend REST (TMDB + datos simulados); cartelera filtrada por
  cercanía (GPS, radio 60 km, respaldo Culiacán); detalle con título en
  inglés, sinopsis, tráiler y horarios; compra simulada con tipo de boleto,
  asientos y precios por formato; recordatorio de estreno con notificación
  local programada (día previo, 10:00) que funciona con la app cerrada.
- Decisiones: casos de uso solo donde hay reglas (`CreateReservation`,
  `ToggleReminder`); el resto de providers llama al repositorio. Notificación
  local inexacta en lugar de FCM (no requiere permiso de alarmas exactas).
  Reintento automático de Riverpod desactivado. `AppFailure` implementa
  `Exception` y se agregó `LocationFailure`. `compileSdk` mínimo 37 por los
  plugins; desugaring activado.
- Archivos relevantes: `backend/`, `lib/core/{network,utils,widgets}`,
  `lib/features/{movies,booking,upcoming,home}`, `test/`, `AndroidManifest.xml`,
  `android/app/build.gradle.kts`, `pubspec.yaml`, `README.md`.
- Validación: `dart format`, `flutter analyze` sin problemas, `flutter test`
  (13 pruebas) y `node --test` (2 pruebas) aprobados; `flutter build apk
  --release` generado (requirió `TEMP` corto en Windows).
- Pendiente: probar en un dispositivo físico (no hubo emulador); desplegar el
  backend en la nube y compilar con `--dart-define=API_BASE_URL=...`;
  obtener una `TMDB_API_KEY`; las reservaciones viven en memoria del servidor.

### 2026-12-01 — Rediseño visual "Dulcería"

- Resumen: tema propio Material 3 claro/oscuro (rojo cubeta como barra
  superior, amarillo mantequilla solo para lo elegido, Barlow Condensed para
  títulos y precios con números tabulares). Tablero de precios con puntos guía
  en boletos, total, cines cercanos y comprobante. Mapa de asientos con pasillo
  y zoom. Aviso "Cines, horarios y precios simulados" en inicio.
- Archivos relevantes: `lib/core/theme/app_theme.dart`,
  `lib/core/widgets/{dulceria,async_states}.dart`, pantallas en
  `lib/features/*/presentation/`, `assets/fonts/` (Barlow Condensed, OFL),
  `pubspec.yaml`, `PRODUCT.md`, `.impeccable/surfaces/lib.md`, `test/app_test.dart`.
- Validación: `dart format`, `flutter analyze` sin problemas, `flutter test`
  (13 pruebas); revisado en teléfono físico (CPH2709) en tema claro y oscuro;
  revisión de diseño independiente con disposición "fix", arreglos aplicados.
- Pendiente: segunda pasada de la revisión de diseño y `DESIGN.md`.

### 2026-12-13 — Pósters reales sin API key

- Resumen: sin `TMDB_API_KEY`, el backend ya no usa películas inventadas sino
  una cartelera real fija (7 en cartelera, 4 estrenos) tomada de
  themoviedb.org, con pósters enlazados a `image.tmdb.org` (no se guardan en
  el repositorio), sinopsis, título en inglés, duración y tráiler.
- Archivos relevantes: `backend/catalog.js`, `backend/catalog.test.js`.
- Validación: `node --test` (3 pruebas) aprobado.
- Pendiente: la lista fija envejece (los estrenos pasados se filtran); con
  `TMDB_API_KEY` se usa la cartelera en vivo.

### 2026-12-13 — Backend en la nube (Render)

- Resumen: `render.yaml` (Blueprint, plan gratis) despliega `backend/` en
  https://cartelera-cinemex-api.onrender.com. La app usa esa URL por defecto y
  espera hasta 60 s para cubrir el arranque en frío del plan gratis.
- Archivos relevantes: `render.yaml`, `lib/core/constants/app_constants.dart`,
  `lib/core/network/api_client.dart`, `README.md`.
- Validación: `/api/health`, `/api/cinemas`, `/api/movies` y `/api/upcoming`
  responden 200 desde Render; `flutter analyze` y `flutter test` (13) aprobados;
  APK release compilado e instalado en el teléfono físico.
- Corrección: si el GPS no responde en 20 s (bajo techo), se usa la última
  ubicación conocida del teléfono antes de mostrar el error
  (`lib/features/movies/data/geolocator_location_service.dart`).
- Pendiente: las reservaciones viven en memoria y se pierden cuando Render
  duerme el servicio.

### 2026-12-14 — Detalle desde Estrenos, aviso de pago y "Tus boletos"

- Resumen: tocar un estreno abre el mismo detalle que en Cartelera; el
  backend da detalle de los estrenos y no genera funciones para películas
  fuera de cartelera (`showtimesForMovie`). Tras el pago aparece un aviso
  "Pago simulado realizado". Nueva pestaña "Tus boletos": `CreateReservation`
  guarda un `PurchasedTicket` (sustituye a `Reservation`) en el teléfono
  mediante el contrato `TicketStore` (`LocalTicketStore`, shared_preferences).
- Archivos relevantes: `backend/{catalog,server,catalog.test}.js`,
  `lib/features/booking/{domain/booking.dart,data/local_ticket_store.dart,presentation/{booking_page,booking_providers,tickets_tab}.dart}`,
  `lib/features/home/presentation/pages/home_page.dart`,
  `lib/features/upcoming/presentation/upcoming_tab.dart`,
  `lib/features/movies/presentation/pages/movie_detail_page.dart`, `test/`.
- Validación: `dart format`, `flutter analyze` sin problemas, `flutter test`
  (15 pruebas) y `node --test` (4 pruebas) aprobados.
- Pendiente: los boletos se guardan solo en el teléfono (se pierden al
  desinstalar la app).