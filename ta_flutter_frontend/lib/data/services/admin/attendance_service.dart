import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class AttendanceService {
  final String baseUrl = AppConfig.baseUrl;

  Future<List<dynamic>> fetchAttendances() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/pemerintah/attendances'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          return responseData['data'] ?? [];
        }
      }
      throw Exception('Gagal mengambil data kehadiran');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

Future<List<dynamic>> fetchAttendanceDetail(int schoolId) async {
  try {
    final headers = await AuthService().getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/pemerintah/attendances/view/$schoolId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = json.decode(response.body);
      if (responseData['success'] == true) {
        return responseData['data'] ?? [];
      }
    }
    throw Exception('Gagal mengambil detail kehadiran');
  } catch (e) {
    throw Exception('Terjadi kesalahan: $e');
  }
}
}