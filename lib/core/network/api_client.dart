import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cartelera_cinemex/core/constants/app_constants.dart';
import 'package:cartelera_cinemex/core/errors/app_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(baseUrl: AppConstants.apiBaseUrl);
  ref.onDispose(client.close);
  return client;
});

/// Fuente de datos HTTP del backend. Traduce fallos a [AppFailure].
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  // Render gratis tarda ~50 s en despertar el servidor tras estar inactivo.
  static const _timeout = Duration(seconds: 60);

  Future<dynamic> get(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    return _send(() => _client.get(uri));
  }

  Future<dynamic> post(String path, Object body) {
    final uri = Uri.parse('$baseUrl$path');
    return _send(
      () => _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  void close() => _client.close();

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on SocketException catch (e) {
      throw NetworkFailure(cause: e);
    } on TimeoutException catch (e) {
      throw NetworkFailure(
        message: 'El servidor tardó demasiado en responder.',
        cause: e,
      );
    } on http.ClientException catch (e) {
      throw NetworkFailure(cause: e);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw DataFailure(cause: e);
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    final serverMessage = decoded is Map ? decoded['error'] as String? : null;
    if (response.statusCode == 400 || response.statusCode == 409) {
      throw BusinessRuleFailure(
        serverMessage ?? 'La solicitud no es válida.',
        cause: response.statusCode,
      );
    }
    if (response.statusCode == 404) {
      throw DataFailure(
        message: serverMessage ?? 'No se encontró la información.',
        cause: response.statusCode,
      );
    }
    throw NetworkFailure(
      message: serverMessage ?? 'El servidor no está disponible.',
      cause: response.statusCode,
    );
  }
}
