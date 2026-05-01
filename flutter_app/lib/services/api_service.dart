import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.1.37:8000';
  final String token;

  ApiService(this.token);

  Map<String, String> get headers => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

  Future<List<dynamic>> searchMember(String query) async {
    final response = await http
        .get(Uri.parse('$baseUrl/members/search?q=$query'), headers: headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Search failed: ${response.body}');
  }

  Future<dynamic> getMember(int personId) async {
    final response = await http
        .get(Uri.parse('$baseUrl/members/$personId'), headers: headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Member fetch failed: ${response.body}');
  }

  Future<dynamic> lookupQr(String tokenValue) async {
    final response = await http
        .get(Uri.parse('$baseUrl/qr/lookup/$tokenValue'), headers: headers)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('QR lookup failed: ${response.body}');
  }
}