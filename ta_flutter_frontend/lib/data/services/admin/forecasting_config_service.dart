import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class ForecastingConfigService {
  final String baseUrl = AppConfig.baseUrl;

  // Mengambil data lengkap (Config & Results)
  Future<Map<String, dynamic>> fetchForecastingData() async {
    try {
      final headers = await AuthService().getHeaders();
      // Menggunakan endpoint pemerintah sesuai contoh response terakhir
      final response = await http.get(
        Uri.parse('$baseUrl/pemerintah/forecast-configs'), 
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Gagal mengambil data');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<bool> updateForecastConfig(int id, double bufferPercentage, int value) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/pemerintah/forecast-configs/$id'),
        headers: headers,
        body: json.encode({
          'buffer_percentage': bufferPercentage,
          'value': value,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}