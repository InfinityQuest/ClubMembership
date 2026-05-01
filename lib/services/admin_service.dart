import 'api_client.dart';

class AdminService {
  final ApiClient _client;
  AdminService(this._client);

  // ── Member ──────────────────────────────────

  Future<Map<String, dynamic>> createMember(
      Map<String, dynamic> body) {
    return _client.postJson('/members/', body: body);
  }

  Future<Map<String, dynamic>> updateMember(
      int personId, Map<String, dynamic> body) {
    return _client.patchJson(
        '/members/$personId', body: body);
  }

  Future<Map<String, dynamic>> getMember(int personId) {
    return _client.getJson('/members/$personId');
  }

  Future<List<dynamic>> searchMembers(String q) {
    return _client.getList('/members/search?q=$q');
  }

  // ── Membership ──────────────────────────────

  Future<Map<String, dynamic>> createMembership(
      Map<String, dynamic> body) {
    return _client.postJson(
        '/members/membership', body: body);
  }

  Future<Map<String, dynamic>> updateMembership(
      int membershipId, Map<String, dynamic> body) {
    return _client.patchJson(
        '/members/membership/$membershipId', body: body);
  }

  // ── Facility access ─────────────────────────

  Future<Map<String, dynamic>> addFacilityAccess(
      Map<String, dynamic> body) {
    return _client.postJson(
        '/members/facility-access', body: body);
  }

  Future<Map<String, dynamic>> updateFacilityAccess(
      int accessId, Map<String, dynamic> body) {
    return _client.patchJson(
        '/members/facility-access/$accessId', body: body);
  }

  // ── Dependents ──────────────────────────────

  Future<Map<String, dynamic>> addDependent(
      Map<String, dynamic> body) {
    return _client.postJson(
        '/members/dependents', body: body);
  }

  Future<Map<String, dynamic>> updateDependent(
      int linkId, Map<String, dynamic> body) {
    return _client.patchJson(
        '/members/dependents/$linkId', body: body);
  }

  Future<Map<String, dynamic>> deleteDependent(
      int linkId) {
    return _client
        .deleteJson('/members/dependents/$linkId');
  }

  // ── Facilities ──────────────────────────────

  Future<List<dynamic>> getAllFacilities() {
    return _client.getList('/facilities/');
  }

  // ── Notifications ────────────────────────────

  Future<Map<String, dynamic>> createNotification(
      Map<String, dynamic> body) {
    return _client.postJson(
        '/notifications/json', body: body);
  }

  Future<List<dynamic>> getAllNotifications() {
    return _client.getList('/notifications/');
  }

  // ── QR ──────────────────────────────────────

  Future<Map<String, dynamic>> generateQr(
      int personId) {
    return _client.postJson('/qr/generate',
        body: {'person_id': personId});
  }

  Future<Map<String, dynamic>> lookupQrToken(
      String token) {
    return _client.getJson('/qr/lookup/$token');
  }
}