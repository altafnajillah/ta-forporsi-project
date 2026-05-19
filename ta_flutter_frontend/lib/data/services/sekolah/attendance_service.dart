import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class AttendanceService {
  final String baseUrl = AppConfig.baseUrl;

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

  // 1. GET DATA
  Future<List<Map<String, dynamic>>> fetchAttendances() async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/sekolah/attendances'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final dataNode = responseData['data'];
          final List<dynamic> apiData = dataNode is List ? dataNode : (dataNode['data'] ?? []);

          // Map data dari API ke format list map
          return apiData.map((item) {
            return {
              'id': item['id'],
              'date': item['tanggal'],
              'total': item['jumlah_hadir'],
            };
          }).toList();
        }
      }
      throw Exception('Gagal mengambil data dari server');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // 2. CREATE DATA (POST)
  Future<bool> createAttendance(String date, int amount) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/sekolah/attendances'),
        headers: headers,
        body: json.encode({
          'tanggal': date,
          'jumlah_hadir': amount,
          'keterangan': 'Harian',
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  // 3. UPDATE DATA (PUT)
  Future<bool> updateAttendance(int id, String date, int amount) async {
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.put(
        Uri.parse('$baseUrl/sekolah/attendances/$id'),
        headers: headers,
        body: json.encode({
          'tanggal': date, 
          'jumlah_hadir': amount
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}