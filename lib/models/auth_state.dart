import 'package:flutter/foundation.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';

enum UserRole { none, admin, member }

class AuthState extends ChangeNotifier {
  final ApiClient _client;
  final AuthService _authService;

  UserRole _role = UserRole.none;
  String? _token;

  AuthState(this._client) : _authService = AuthService(_client);

  UserRole get role => _role;
  String? get token => _token;

  Future<void> tryRestoreSession() async {
    final t = await _client.getToken();
    if (t == null) return;
    _token = t;
    _role = UserRole.member;
    notifyListeners();
  }

  Future<void> loginAsAdmin(String username, String password) async {
    final res = await _authService.loginAdmin(username, password);
    final token = res['access_token'] as String;
    final role = res['role'] as String?;
    _token = token;
    await _client.setToken(token);
    _role = role == 'admin' ? UserRole.admin : UserRole.none;
    notifyListeners();
  }

  Future<void> loginAsMember(String username, String password) async {
    final res = await _authService.loginMember(username, password);
    final token = res['access_token'] as String;
    final role = res['role'] as String?;
    _token = token;
    await _client.setToken(token);
    _role = role == 'member' ? UserRole.member : UserRole.none;
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _role = UserRole.none;
    await _client.clearToken();
    notifyListeners();
  }
}