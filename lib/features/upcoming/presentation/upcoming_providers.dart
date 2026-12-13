import 'package:cartelera_cinemex/core/network/api_client.dart';
import 'package:cartelera_cinemex/features/upcoming/data/local_reminder_repository.dart';
import 'package:cartelera_cinemex/features/upcoming/data/upcoming_repository_impl.dart';
import 'package:cartelera_cinemex/features/upcoming/domain/upcoming.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final upcomingRepositoryProvider = Provider<UpcomingRepository>(
  (ref) => UpcomingRepositoryImpl(ref.watch(apiClientProvider)),
);

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => LocalReminderRepository(),
);

final upcomingProvider = FutureProvider<List<UpcomingMovie>>(
  (ref) => ref.watch(upcomingRepositoryProvider).getUpcoming(),
);

/// IDs de estrenos con recordatorio guardado.
class Reminders extends AsyncNotifier<Set<int>> {
  @override
  Future<Set<int>> build() => ref.watch(reminderRepositoryProvider).savedIds();

  /// Lanza [AppFailure] si no se puede guardar; el estado previo se conserva.
  Future<bool> toggle(UpcomingMovie movie) async {
    final current = await future;
    final saved = await ToggleReminder(ref.read(reminderRepositoryProvider))(
      movie,
      isSaved: current.contains(movie.id),
      now: DateTime.now(),
    );
    state = AsyncData({
      ...current.where((id) => id != movie.id),
      if (saved) movie.id,
    });
    return saved;
  }
}

final remindersProvider = AsyncNotifierProvider<Reminders, Set<int>>(
  Reminders.new,
);
