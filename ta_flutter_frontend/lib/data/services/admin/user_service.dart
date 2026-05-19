import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class UserService {
  final String baseUrl = AppConfig.baseUrl;

  // GET DATA
  Future<List<dynamic>> fetchUsers() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/pemerintah/users'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          // Mengambil dari responseData['data']['data'] sesuai struktur paginasi Laravel
          return responseData['data']['data'] ?? [];
        }
      }
      throw Exception('Gagal mengambil data pengguna');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // CREATE DATA
  Future<bool> createUser(Map<String, dynamic> userData) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/pemerintah/users'), // Sesuaikan endpoint Create
        headers: headers,
        body: json.encode(userData),
      );

      // Biasanya API create mengembalikan status 201 Created atau 200 OK
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // UPDATE DATA
  Future<bool> updateUser(int id, Map<String, dynamic> userData) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/pemerintah/users/$id'), // Sesuaikan endpoint Update
        headers: headers,
        body: json.encode(userData),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}