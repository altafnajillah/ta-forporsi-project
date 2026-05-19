import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class RequestService {
  final String baseUrl = AppConfig.baseUrl;

  Future<List<dynamic>> fetchPortionRequests() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/sppg/portion-requests'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          // Mengambil array dari node data -> data sesuai format JSON Anda
          return responseData['data']['data'] ?? [];
        }
      }
      throw Exception('Gagal mengambil data permintaan porsi');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}