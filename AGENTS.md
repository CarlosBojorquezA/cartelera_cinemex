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

- La Fase 0 está implementada.
- No están implementadas películas, ubicación, funciones, reservaciones,
  favoritos ni notificaciones.
- La Fase 1 debe comenzar solo cuando el usuario la solicite o apruebe.
- Para datos de películas, empieza con una fuente controlada/mock mientras se
  investiga la fuente real; cambiar el datasource no debe afectar dominio o UI.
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
