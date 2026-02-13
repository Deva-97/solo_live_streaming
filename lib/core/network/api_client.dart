import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/app_exception.dart';

class ApiClient {
  ApiClient({required http.Client httpClient, required String baseUrl})
    : _httpClient = httpClient,
      _baseUrl = baseUrl;

  final http.Client _httpClient;
  final String _baseUrl;

  Future<Map<String, dynamic>> get({
    required String path,
    required Map<String, String> headers,
    required Map<String, String> queryParameters,
  }) async {
    if (_baseUrl.isEmpty) {
      throw const AppException(
        'TOKEN_API_BASE_URL is not configured. Run with --dart-define.',
      );
    }

    final String normalizedBase = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;

    final Uri uri = Uri.parse(
      '$normalizedBase$path',
    ).replace(queryParameters: queryParameters);

    final http.Response response = await _httpClient.get(uri, headers: headers);
    final dynamic decoded = response.body.isNotEmpty
        ? jsonDecode(response.body)
        : <String, dynamic>{};

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is! Map<String, dynamic>) {
        throw const AppException('Invalid response format.');
      }
      return decoded;
    }

    final String message = decoded is Map<String, dynamic>
        ? (decoded['error']?.toString() ??
              decoded['message']?.toString() ??
              'Request failed.')
        : 'Request failed.';
    throw AppException(message, code: response.statusCode.toString());
  }
}
