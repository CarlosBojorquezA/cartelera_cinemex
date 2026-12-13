/// Error conocido que una capa superior puede presentar o transformar.
///
/// [message] debe ser seguro y comprensible para el usuario. [cause] conserva
/// el error técnico para diagnóstico, pero no debe mostrarse directamente.
sealed class AppFailure implements Exception {
  const AppFailure(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message (causa: $cause)';
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    String message = 'No se pudo establecer conexión. Intenta de nuevo.',
    Object? cause,
  }) : super(message, cause: cause);
}

final class DataFailure extends AppFailure {
  const DataFailure({
    String message = 'No se pudieron interpretar los datos recibidos.',
    Object? cause,
  }) : super(message, cause: cause);
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message, {super.cause});
}

final class BusinessRuleFailure extends AppFailure {
  const BusinessRuleFailure(super.message, {super.cause});
}

/// Permiso de ubicación negado o GPS apagado.
final class LocationFailure extends AppFailure {
  const LocationFailure(super.message, {super.cause});
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({
    String message = 'Ocurrió un error inesperado. Intenta de nuevo.',
    Object? cause,
  }) : super(message, cause: cause);
}

/// Mensaje apto para el usuario a partir de cualquier error.
String userMessage(Object error) =>
    error is AppFailure ? error.message : const UnexpectedFailure().message;
