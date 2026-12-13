abstract final class AppConstants {
  static const appName = 'Cartelera Cinemex';

  /// URL del backend. Se cambia al compilar:
  /// `flutter build apk --dart-define=API_BASE_URL=https://mi-api.com/api`.
  /// Por defecto, el backend desplegado en Render. Para el emulador con el
  /// backend local: `--dart-define=API_BASE_URL=http://10.0.2.2:8080/api`.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://cartelera-cinemex-api.onrender.com/api',
  );
}
