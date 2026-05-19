import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class PortionService {
  final String baseUrl = AppConfig.baseUrl;

  // 1. GET DATA SCHOOL
  Future<int?> fetchMaxSiswa() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/sekolah/school'), headers: headers);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          return data['data']['jumlah_siswa_total'];
        }
      }
      return null;
    } catch (e) {
      throw Exception('Gagal mengambil data sekolah: $e');
    }
  }

  // 2. GET DATA PORTION REQUESTS
  Future<List<Map<String, dynamic>>> fetchPortionRequests() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/sekolah/portion-requests'), headers: headers);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          List<Map<String, dynamic>> requests = List<Map<String, dynamic>>.from(data['data']['data']);
          // Mengurutkan dari tanggal terbaru langsung dari service
          requests.sort((a, b) => b['tanggal'].compareTo(a['tanggal']));
          return requests;
        }
      }
      return [];
    } catch (e) {
      throw Exception('Gagal mengambil riwayat porsi: $e');
    }
  }

  // 3. CREATE DATA (POST)
  Future<bool> createPortionRequest(Map<String, dynamic> body) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/sekolah/portion-requests'),
        headers: headers,
        body: json.encode(body),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal mengirim permintaan porsi: $e');
    }
  }

  // 4. UPDATE DATA (PUT)
  Future<bool> updatePortionRequest(dynamic id, Map<String, dynamic> body) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/sekolah/portion-requests/$id'),
        headers: headers,
        body: json.encode(body),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Gagal memperbarui permintaan porsi: $e');
    }
  }
}