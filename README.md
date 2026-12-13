# Cartelera Cinemex

Aplicación académica Android (Flutter) para consultar la cartelera de cines
cercanos, ver detalle y tráiler, simular la compra de boletos y recibir un aviso
un día antes del estreno de las películas guardadas.

## Componentes

| Parte | Carpeta | Tecnología |
|---|---|---|
| App (front-end) | `lib/` | Flutter 3.47 · Dart 3.13 · Riverpod · go_router |
| Backend (API REST) | `backend/` | Node.js ≥ 18, sin dependencias externas |
| Datos de películas | — | [TMDB API](https://developer.themoviedb.org/) (pósters, título en inglés, sinopsis, tráiler) |

Cinemex no ofrece una API pública, así que **las películas en cartelera y los
próximos estrenos vienen de TMDB (región MX)**. Los **cines, horarios, asientos
y compras son simulados** en el backend. Sin `TMDB_API_KEY`, el backend usa
una cartelera real fija (diciembre 2026) con pósters enlazados desde TMDB, para
poder probar todo sin una key.

## Funciones (criterios del proyecto)

1. **Cartelera con pósters y nombre**, solo de películas en **cines cercanos**
   (≤ 60 km por GPS; si no hay ninguno, los 2 más cercanos). Si se niega el
   permiso de ubicación, se puede usar Culiacán como respaldo.
2. **Fechas, horarios y cines** de la película elegida (hoy y 2 días más).
3. **Nombre en inglés, sinopsis y tráiler** (abre YouTube).
4. **Compra simulada**: tipo de boleto (adulto, niño, adulto mayor,
   estudiante), selección de asientos disponibles y total. El precio cambia
   por tipo y por formato (2D/3D/IMAX). El servidor rechaza asientos ocupados.
5. **Aviso de estreno**: en la pestaña *Estrenos*, la campana guarda la
   preferencia y programa una notificación local para el día anterior al
   estreno a las 10:00. Android la entrega aunque la app esté cerrada
   (AlarmManager), y se reprograma si se reinicia el teléfono.

## Ejecutar el backend

```bash
cd backend
# PowerShell: $env:TMDB_API_KEY="tu_api_key_v3"
TMDB_API_KEY=tu_api_key_v3 npm start      # http://localhost:8080/api
npm test
```

Endpoints: `GET /api/health`, `/api/cinemas`, `/api/movies`,
`/api/movies/:id`, `/api/movies/:id/showtimes?cinemaIds=a,b`,
`/api/showtimes/:id/seats`, `/api/upcoming`, `POST /api/reservations`.

**Render (configurado):** el repositorio incluye `render.yaml`. En
[render.com](https://render.com) entra con GitHub, elige *New > Blueprint*,
selecciona este repositorio y pulsa *Apply*. El plan gratis se duerme tras 15
minutos sin uso; la primera petición tarda ~50 s (la app espera hasta 60 s).

También se puede desplegar en cualquier nube que ejecute Node (Render,
Railway, Fly.io, Google Cloud Run…): comando `npm start`, variable
`TMDB_API_KEY`. El puerto se toma de `PORT`.

> Las reservaciones se guardan en memoria: se pierden al reiniciar el servidor.

**Probar en un teléfono por USB** (sin desplegar): con el backend corriendo,
`adb reverse tcp:8080 tcp:<PUERTO_DEL_BACKEND>` y compilar con
`--dart-define=API_BASE_URL=http://localhost:8080/api`. Si otro programa (p. ej.
Apache de XAMPP) ya usa el 8080, inicia el backend con `PORT=3005`.

## Ejecutar / compilar la app

```bash
flutter pub get
flutter analyze
flutter test
# Por defecto la app usa el backend en Render:
# https://cartelera-cinemex-api.onrender.com/api
flutter run
flutter build apk --release
# Con el backend local en el emulador:
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api
```

APK resultante: `build/app/outputs/flutter-apk/app-release.apk`.

**Windows:** si Gradle falla con `Unable to establish loopback connection`,
compila con una carpeta temporal corta:
`$env:TEMP='C:\tmp'; $env:TMP='C:\tmp'; flutter build apk --release`.

## Arquitectura

Feature-first; cada feature tiene solo las capas que usa.

```text
lib/
├── core/        constants, errors, network (ApiClient), routing, theme, utils, widgets
└── features/
    ├── home/      pestañas Cartelera / Estrenos
    ├── movies/    domain (entidades, proximidad, contratos) · data (API, GPS) · presentation
    ├── booking/   domain (precios, validación, CreateReservation) · data · presentation
    └── upcoming/  domain (fecha del aviso, ToggleReminder) · data (API, preferencias + notificaciones) · presentation
backend/
├── server.js    rutas HTTP
└── catalog.js   TMDB + cines/funciones/asientos simulados
```

Flujo: `Pantalla → provider (Riverpod) → caso de uso / repositorio (contrato)
→ implementación → ApiClient / plugin`. Las reglas de negocio (cercanía,
precios, validación de asientos, fecha del aviso) son Dart puro en `domain/` y
tienen pruebas unitarias.

## Librerías

| Paquete | Uso |
|---|---|
| `flutter_riverpod` | estado e inyección de dependencias |
| `go_router` | rutas centralizadas |
| `http` | llamadas al backend |
| `geolocator` | ubicación del usuario |
| `url_launcher` | abrir el tráiler en YouTube |
| `shared_preferences` | guardar los estrenos marcados |
| `flutter_local_notifications` + `timezone` | aviso programado del estreno |

## Pruebas

- `test/domain_test.dart`: cercanía, precios, validación de compra y fecha del aviso.
- `test/app_test.dart`: cartelera filtrada, respaldo sin GPS y flujo completo de compra.
- `backend/catalog.test.js`: funciones por cine y validación de reservaciones.
