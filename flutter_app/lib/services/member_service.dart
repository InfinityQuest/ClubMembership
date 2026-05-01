import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/app_config.dart';
import 'api_client.dart';

class MemberService {
  final ApiClient _client;
  MemberService(this._client);

  Future<Map<String, dynamic>> getMyProfile() {
    return _client.getJson('/members/me/profile');
  }

  Future<List<dynamic>> searchMembers(String q) {
    return _client.getList('/members/search?q=$q');
  }

  Future<Map<String, dynamic>> getMember(int personId) {
    return _client.getJson('/members/$personId');
  }

  Future<List<dynamic>> getMyNotifications() {
    return _client.getList('/notifications/my');
  }

  Future<Map<String, dynamic>> updateMyProfile(
      Map<String, dynamic> body) {
    return _client.patchJson('/members/me/profile',
        body: body);
  }

  Future<Map<String, dynamic>> addMyDependent(
      Map<String, dynamic> body) {
    return _client.postJson('/members/me/dependents',
        body: body);
  }

  String photoUrl(int personId) {
    return _client.fileUrl('/members/$personId/photo');
  }

  Future<String> uploadMyPhoto(File photo) async {
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'access_token');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
          '${AppConfig.apiBaseUrl}/members/me/profile-photo'),
    );

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final ext = photo.path.split('.').last.toLowerCase();
    final contentType = ext == 'png'
        ? MediaType('image', 'png')
        : MediaType('image', 'jpeg');

    request.files.add(await http.MultipartFile.fromPath(
      'photo',
      photo.path,
      contentType: contentType,
    ));

    final response = await request.send();
    final body =
        await response.stream.bytesToString();

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return 'Photo uploaded successfully';
    }
    throw Exception(
        'Photo upload failed: ${response.statusCode} $body');
  }

  Future<String> uploadDependentPhoto(
      int personId, File photo) async {
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'access_token');

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(
          '${AppConfig.apiBaseUrl}/members/$personId/photo'),
    );

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final ext = photo.path.split('.').last.toLowerCase();
    final contentType = ext == 'png'
        ? MediaType('image', 'png')
        : MediaType('image', 'jpeg');

    request.files.add(await http.MultipartFile.fromPath(
      'photo',
      photo.path,
      contentType: contentType,
    ));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return 'Photo uploaded successfully';
    }
    throw Exception(
        'Photo upload failed: ${response.statusCode} $body');
  }
}