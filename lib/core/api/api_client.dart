import 'dart:convert';
import 'dart:io' show SocketException;

import 'package:http/http.dart' as http;
import 'package:management_app/import_bindings.dart';

/// A request the server answered with an error status.
class BackendException extends AppException {
  const BackendException(super.message, {this.statusCode});

  final int? statusCode;
}

/// JSON client for the backend (Django REST, token auth).
///
/// Every request sends `Authorization: Token <key>` once [configure] has a
/// token provider. Failures are thrown as [AppException] with a message that
/// can be shown as is; a 401 also calls [configure]'s `onUnauthorized`.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const _timeout = Duration(seconds: 25);

  http.Client _http = http.Client();

  /// Replaces the HTTP client; tests use it to answer requests themselves.
  @visibleForTesting
  set client(http.Client client) => _http = client;
  String? Function()? _token;
  VoidCallback? _onUnauthorized;

  void configure({required String? Function() token, required VoidCallback onUnauthorized}) {
    _token = token;
    _onUnauthorized = onUnauthorized;
  }

  /// [token] overrides the session token, e.g. right after login before
  /// the session is stored.
  Future<dynamic> get(String path, {Map<String, Object?> query = const {}, String? token}) =>
      _send('GET', path, query: query, token: token);

  Future<dynamic> post(String path, {Object? body, bool authenticated = true}) =>
      _send('POST', path, body: body, authenticated: authenticated);

  Future<dynamic> patch(String path, {Object? body}) => _send('PATCH', path, body: body);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, Object?> query = const {},
    Object? body,
    bool authenticated = true,
    String? token,
  }) async {
    final uri = _uri(path, query);
    final auth = authenticated ? token ?? _token?.call() : null;
    final request = http.Request(method, uri)
      ..headers.addAll({
        'Accept': 'application/json',
        if (body != null) 'Content-Type': 'application/json; charset=utf-8',
        if (auth != null && auth.isNotEmpty) 'Authorization': authorizationHeader(auth),
      });
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _http.send(request).timeout(_timeout));
    } on SocketException catch (e) {
      throw AppException(_withDetail('No internet connection. Check your network and try again.', e.message, uri));
    } on TimeoutException {
      throw const AppException('The server is taking too long. Please try again.');
    } on http.ClientException catch (e) {
      throw AppException(_withDetail('Could not reach the server. Please try again.', e.message, uri));
    } on Exception catch (e) {
      // TLS, proxy and other socket-level failures.
      throw AppException(_withDetail('Could not reach the server. Please try again.', '$e', uri));
    }

    AppLogger.debug('$method ${uri.path} → ${response.statusCode}');
    final data = _decode(response);

    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (response.statusCode == 401 && request.headers.containsKey('Authorization')) {
      _onUnauthorized?.call();
      throw const BackendException('Session expired. Please login again.', statusCode: 401);
    }
    final message = _errorMessage(data) ?? _statusMessage(response.statusCode);
    throw BackendException(
      _withDetail(message, 'HTTP ${response.statusCode}', uri),
      statusCode: response.statusCode,
    );
  }

  /// `Token <key>`. The login response already sends "Token <key>", so a
  /// prefix in [token] is not repeated.
  static String authorizationHeader(String token) => 'Token ${bareToken(token)}';

  /// [token] without a leading "Token " or "Bearer ".
  static String bareToken(String token) =>
      token.trim().replaceFirst(RegExp(r'^(Token|Bearer)\s+', caseSensitive: false), '');

  /// Adds the status and endpoint to [message] outside production, so a
  /// screenshot from a tester shows exactly which call failed.
  static String _withDetail(String message, String detail, Uri uri) =>
      AppEnv.isProduction ? message : '$message\n[$detail · ${uri.path}]';

  Uri _uri(String path, Map<String, Object?> query) {
    final base = AppEnv.baseUrl.endsWith('/')
        ? AppEnv.baseUrl.substring(0, AppEnv.baseUrl.length - 1)
        : AppEnv.baseUrl;
    final params = {
      for (final entry in query.entries)
        if (entry.value != null) entry.key: '${entry.value}',
    };
    return Uri.parse('$base$path').replace(queryParameters: params.isEmpty ? null : params);
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return null;
    }
  }

  /// First readable message from a DRF error body:
  /// {"detail": "..."}, {"message": "..."}, {"field": ["..."]} or ["..."].
  static String? _errorMessage(Object? data) {
    if (data is String && data.isNotEmpty) return data;
    if (data is List && data.isNotEmpty) return _errorMessage(data.first);
    if (data is! Map) return null;

    for (final key in const ['detail', 'message', 'error', 'non_field_errors']) {
      if (_errorMessage(data[key]) case final String message) return message;
    }
    for (final entry in data.entries) {
      if (entry.key == 'status') continue;
      if (_errorMessage(entry.value) case final String message) return message;
    }
    return null;
  }

  static String _statusMessage(int status) => switch (status) {
        403 => 'You do not have permission to do this.',
        404 => 'Not found.',
        >= 500 => 'Server error. Please try again later.',
        _ => AppException.genericMessage,
      };
}

/// Helpers for reading loosely typed JSON from the API.
extension JsonRead on Map<String, dynamic> {
  String str(String key) => '${this[key] ?? ''}';

  int integer(String key) => switch (this[key]) {
        final num n => n.toInt(),
        final String s => int.tryParse(s) ?? num.tryParse(s)?.toInt() ?? 0,
        _ => 0,
      };

  double decimal(String key) => switch (this[key]) {
        final num n => n.toDouble(),
        final String s => double.tryParse(s) ?? 0,
        _ => 0,
      };

  /// true for true, 1, "1", "true" and any non-zero number.
  bool flag(String key) => switch (this[key]) {
        final bool b => b,
        final num n => n != 0,
        final String s => s == '1' || s.toLowerCase() == 'true',
        _ => false,
      };

  List<Map<String, dynamic>> list(String key) => [
        for (final item in this[key] as List? ?? const [])
          if (item is Map<String, dynamic>) item,
      ];
}
