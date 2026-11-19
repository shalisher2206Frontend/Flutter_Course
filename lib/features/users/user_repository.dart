import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    const path = '/users';
    final data = await _get(path);
    return _parse(
      path,
      () => [
        for (final row in data as List<dynamic>)
          User.fromJson(row as Map<String, dynamic>),
      ],
    );
  }

  Future<User> getById(int id) async {
    final path = '/users/$id';
    final data = await _get(path);
    return _parse(path, () => User.fromJson(data as Map<String, dynamic>));
  }

  Future<User> create(User draft) async {
    const path = '/users';
    final data = await _api.read(
      (http.Client client) => client.post(
        Uri.https(_api.host, path),
        headers: _api.jsonHeaders,
        body: jsonEncode(draft.toJson()..remove('id')),
      ),
      expectedStatus: 201,
    );
    return _parse(path, () => User.fromJson(data as Map<String, dynamic>));
  }

  Future<Object?> _get(String path) {
    return _api.read(
      (http.Client client) =>
          client.get(Uri.https(_api.host, path), headers: _api.headers),
    );
  }

  T _parse<T>(String path, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (error) {
      throw BadResponseException('$path: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$path: ${error.message}');
    }
  }
}
