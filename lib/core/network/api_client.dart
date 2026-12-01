import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../constants/api_config.dart';
import '../constants/app_strings.dart';
import 'api_exception.dart';
import 'downloaded_file.dart';

class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _execute(
      () => _http.post(
        ApiConfig.uri(endpoint),
        headers: _headers(token: token, jsonBody: true),
        body: jsonEncode(body ?? const {}),
      ),
    );
  }

  Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, dynamic>? body,
    String? token,
  }) {
    return _execute(
      () => _http.delete(
        ApiConfig.uri(endpoint),
        headers: _headers(token: token, jsonBody: true),
        body: jsonEncode(body ?? const {}),
      ),
    );
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    String? token,
    Map<String, String>? query,
  }) {
    var uri = ApiConfig.uri(endpoint);
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(
        queryParameters: {
          ...uri.queryParameters,
          ...query,
        },
      );
    }

    return _execute(
      () => _http.get(uri, headers: _headers(token: token)),
    );
  }

  Future<DownloadedFile> download(
    String endpoint, {
    String? token,
    Map<String, String>? query,
    String fallbackFilename = 'document.pdf',
  }) async {
    var uri = ApiConfig.uri(endpoint);
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(
        queryParameters: {
          ...uri.queryParameters,
          ...query,
        },
      );
    }

    try {
      final response = await _http
          .get(uri, headers: _headers(token: token))
          .timeout(ApiConfig.downloadTimeout);
      return _decodeFile(response, fallbackFilename: fallbackFilename);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on SocketException catch (error) {
      throw ApiException(_unreachableMessage(error.message));
    } on http.ClientException catch (error) {
      throw ApiException(_unreachableMessage(error.message));
    }
  }

  Map<String, String> _headers({
    String? token,
    bool jsonBody = false,
    String accept = 'application/json',
  }) {
    return {
      'Accept': accept,
      if (jsonBody) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> _execute(
    Future<http.Response> Function() send,
  ) async {
    try {
      final response = await send().timeout(ApiConfig.timeout);
      return _decode(response);
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } on SocketException catch (error) {
      throw ApiException(_unreachableMessage(error.message));
    } on http.ClientException catch (error) {
      throw ApiException(_unreachableMessage(error.message));
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> json = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        json = decoded;
      }
    } catch (_) {
      throw ApiException(
        'Unexpected response from the server.',
        statusCode: response.statusCode,
      );
    }

    final message = json['message'] is String && (json['message'] as String).isNotEmpty
        ? json['message'] as String
        : 'Something went wrong.';
    final status = json['status'];
    final ok = response.statusCode >= 200 &&
        response.statusCode < 300 &&
        status != 'error';

    if (!ok) {
      throw ApiException(message, statusCode: response.statusCode);
    }

    return json;
  }

  DownloadedFile _decodeFile(
    http.Response response, {
    required String fallbackFilename,
  }) {
    final bytes = response.bodyBytes;
    if (_isPdf(bytes) && response.statusCode >= 200 && response.statusCode < 300) {
      return DownloadedFile(
        bytes: Uint8List.fromList(bytes),
        filename: DownloadedFile.filenameFrom(
          response.headers['content-disposition'],
          fallback: fallbackFilename,
        ),
      );
    }

    Map<String, dynamic> json = {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        json = decoded;
      }
    } catch (_) {
      throw ApiException(
        response.statusCode >= 200 && response.statusCode < 300
            ? 'Unexpected response from the server.'
            : 'Unable to download the PDF.',
        statusCode: response.statusCode,
      );
    }

    final message = json['message'] is String && (json['message'] as String).isNotEmpty
        ? json['message'] as String
        : 'Unable to download the PDF.';
    throw ApiException(message, statusCode: response.statusCode);
  }

  bool _isPdf(List<int> bytes) {
    return bytes.length >= 4 &&
        bytes[0] == 0x25 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x44 &&
        bytes[3] == 0x46;
  }

  String _unreachableMessage(String? detail) {
    final text = (detail ?? '').trim();
    if (text.isEmpty) return AppStrings.serverUnreachable;
    return '${AppStrings.serverUnreachable} ($text)';
  }
}
