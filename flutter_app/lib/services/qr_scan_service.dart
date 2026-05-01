import 'api_client.dart';

class QrScanService {
  final ApiClient _client;
  QrScanService(this._client);

  Future<Map<String, dynamic>> lookupQrToken(String token) {
    return _client.getJson('/qr/lookup/$token');
  }
}