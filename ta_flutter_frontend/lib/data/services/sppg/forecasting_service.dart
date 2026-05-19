import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class SppgForecastingService {
  final String baseUrl = AppConfig.baseUrl;

  Future<Map<String, dynamic>> fetchForecastingData() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/sppg/forecasting'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Gagal mengambil data peramalan SPPG');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}