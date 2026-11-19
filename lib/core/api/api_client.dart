import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

export 'package:http/http.dart' show Client;

class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  final http.Client _client;
  final String host;

  Map<String, String> get headers => const {'Accept': 'application/json'};

  Map<String, String> get jsonHeaders => {
    ...headers,
    'Content-Type': 'application/json',
  };

  Future<Object?> read(
    Future<http.Response> Function(http.Client client) call, {
    int? expectedStatus,
  }) async {
    final response = await _send(() => call(_client));
    if (kDebugMode) {
      final request = response.request;
      log(
        '${request?.method} ${request?.url.path} → ${response.statusCode}',
        name: 'api',
      );
    }
    _check(response, expectedStatus);
    return _decode(response);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response response, int? expectedStatus) {
    final status = response.statusCode;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    if (status < 200 ||
        status >= 300 ||
        (expectedStatus != null && status != expectedStatus)) {
      throw BadResponseException('Unexpected HTTP status $status');
    }
  }

  Object? _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  void close() => _client.close();
}
