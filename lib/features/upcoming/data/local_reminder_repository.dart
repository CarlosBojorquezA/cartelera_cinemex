import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:cartelera_cinemex/features/upcoming/domain/upcoming.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Preferencias en el teléfono + notificación local programada por Android
/// (AlarmManager), que llega aunque la app esté cerrada o en segundo plano.
class LocalReminderRepository implements ReminderRepository {
  LocalReminderRepository({
    SharedPreferencesAsync? prefs,
    FlutterLocalNotificationsPlugin? notifications,
  }) : _prefs = prefs ?? SharedPreferencesAsync(),
       _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  static const _key = 'upcoming_reminders';
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'estrenos',
      'Estrenos',
      channelDescription: 'Aviso un día antes del estreno de tus películas.',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final SharedPreferencesAsync _prefs;
  final FlutterLocalNotificationsPlugin _notifications;
  Future<void>? _initialized;

  Future<void> _init() => _initialized ??= () async {
    tz_data.initializeTimeZones();
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }();

  @override
  Future<Set<int>> savedIds() async {
    final list = await _prefs.getStringList(_key) ?? const [];
    return list.map(int.parse).toSet();
  }

  @override
  Future<void> save(UpcomingMovie movie, DateTime at) async {
    await _init();
    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await android?.requestNotificationsPermission() ?? true;
    if (!granted) {
      throw const BusinessRuleFailure(
        'Activa las notificaciones para recibir el aviso del estreno.',
      );
    }
    const title = 'Mañana se estrena';
    final body = '${movie.title} llega a Cinemex. ¡Aparta tus boletos!';
    if (!at.isAfter(DateTime.now())) {
      await _notifications.show(
        id: movie.id,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } else {
      await _notifications.zonedSchedule(
        id: movie.id,
        // Instante absoluto: se convierte la hora local a UTC.
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: _details,
        // Inexacto: no requiere el permiso de alarmas exactas; puede variar
        // unos minutos, suficiente para un aviso del día previo.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
      );
    }
    final ids = await savedIds()
      ..add(movie.id);
    await _prefs.setStringList(_key, [for (final id in ids) '$id']);
  }

  @override
  Future<void> remove(int movieId) async {
    await _init();
    await _notifications.cancel(id: movieId);
    final ids = await savedIds()
      ..remove(movieId);
    await _prefs.setStringList(_key, [for (final id in ids) '$id']);
  }
}
