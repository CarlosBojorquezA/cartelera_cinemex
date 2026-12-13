abstract final class AppConstants {
  static const appName = 'Cartelera Cinemex';

  /// URL del backend. Se cambia al compilar:
  /// `flutter build apk --dart-define=API_BASE_URL=https://mi-api.com/api`.
  /// El valor por defecto apunta a la PC anfitriona desde el emulador Android.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080/api',
  );
}
