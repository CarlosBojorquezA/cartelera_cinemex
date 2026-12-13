import 'package:cartelera_cinemex/core/errors/app_failure.dart';

class UpcomingMovie {
  const UpcomingMovie({
    required this.id,
    required this.title,
    required this.posterUrl,
    required this.releaseDate,
  });

  final int id;
  final String title;
  final String? posterUrl;

  /// Fecha de estreno (medianoche local).
  final DateTime releaseDate;
}

/// Hora del aviso el día previo al estreno.
const reminderHour = 10;

/// Momento del aviso: un día antes del estreno a las [reminderHour].
/// Si esa hora ya pasó pero el estreno sigue en el futuro, avisa de inmediato
/// ([now]). Devuelve null si la película ya se estrenó.
DateTime? reminderTimeFor(DateTime releaseDate, DateTime now) {
  final release = DateTime(
    releaseDate.year,
    releaseDate.month,
    releaseDate.day,
  );
  final today = DateTime(now.year, now.month, now.day);
  if (!release.isAfter(today)) return null;
  final reminder = DateTime(
    release.year,
    release.month,
    release.day - 1,
    reminderHour,
  );
  return reminder.isAfter(now) ? reminder : now;
}

abstract interface class UpcomingRepository {
  Future<List<UpcomingMovie>> getUpcoming();
}

abstract interface class ReminderRepository {
  Future<Set<int>> savedIds();

  /// Guarda la preferencia y programa la notificación en [at].
  Future<void> save(UpcomingMovie movie, DateTime at);

  Future<void> remove(int movieId);
}

/// Caso de uso: guarda o quita el recordatorio de un estreno.
/// Devuelve true si quedó guardado.
class ToggleReminder {
  const ToggleReminder(this._repository);

  final ReminderRepository _repository;

  Future<bool> call(
    UpcomingMovie movie, {
    required bool isSaved,
    required DateTime now,
  }) async {
    if (isSaved) {
      await _repository.remove(movie.id);
      return false;
    }
    final at = reminderTimeFor(movie.releaseDate, now);
    if (at == null) {
      throw const BusinessRuleFailure('Esta película ya se estrenó.');
    }
    await _repository.save(movie, at);
    return true;
  }
}
