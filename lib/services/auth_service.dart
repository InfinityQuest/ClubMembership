import 'api_client.dart';

class AuthService {
  final ApiClient _client;
  AuthService(this._client);

  Future<Map<String, dynamic>> loginAdmin(
    String username,
    String password,
  ) {
    return _client.postForm('/auth/token', body: {
      'username': username,
      'password': password,
      'grant_type': 'password',
    });
  }

  Future<Map<String, dynamic>> loginMember(
    String username,
    String password,
  ) {
    return _client.postJson('/auth/member-login', body: {
      'username': username,
      'password': password,
    });
  }
}