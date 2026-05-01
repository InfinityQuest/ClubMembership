import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/app_config.dart';

class ApiClient {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<String?> getToken() async {
    return _storage.read(key: 'access_token');
  }

  Future<void> setToken(String token) async {
    await _storage.write(key: 'access_token', value: token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: 'access_token');
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> getJson(String path) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final headers = await _authHeaders();
    final res = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception(
        'GET $path failed: ${res.statusCode} ${res.body}');
  }

  Future<List<dynamic>> getList(String path) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final headers = await _authHeaders();
    final res = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as List<dynamic>;
    }
    throw Exception(
        'GET $path failed: ${res.statusCode} ${res.body}');
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final headers = await _authHeaders();
    final res = await http
        .post(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception(
        'POST $path failed: ${res.statusCode} ${res.body}');
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final headers = await _authHeaders();
    final res = await http
        .patch(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception(
        'PATCH $path failed: ${res.statusCode} ${res.body}');
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final headers = await _authHeaders();
    final res = await http
        .delete(uri, headers: headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception(
        'DELETE $path failed: ${res.statusCode} ${res.body}');
  }

  Future<Map<String, dynamic>> postForm(
    String path, {
    required Map<String, String> body,
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    final token = await getToken();
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/x-www-form-urlencoded',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final res = await http
        .post(uri, headers: headers, body: body)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception(
        'POST $path failed: ${res.statusCode} ${res.body}');
  }

  String fileUrl(String relativePath) {
    return '${AppConfig.apiBaseUrl}$relativePath';
  }
}