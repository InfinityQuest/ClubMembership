import 'api_client.dart';

class QrService {
  final ApiClient _client;
  QrService(this._client);

  Future<Map<String, dynamic>> getMyQr() {
    return _client.getJson('/qr/my-qr');
  }

  String myQrImageUrl() {
    return _client.fileUrl('/qr/my-qr/image');
  }
}