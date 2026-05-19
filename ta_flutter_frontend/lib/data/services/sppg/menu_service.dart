import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ta_flutter_frontend/core/config/app_config.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';

class MenuService {
  final String baseUrl = AppConfig.baseUrl;

  Future<List<Map<String, dynamic>>> fetchMenus() async {
    final url = Uri.parse('$baseUrl/sppg/menus');
    
    try {
      final headers = await AuthService().getHeaders();
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        if (responseData['success'] == true) {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Gagal mengambil data');
        }
      } else {
        throw Exception('Gagal memuat data menu. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan jaringan: $e');
    }
  }

  Future<bool> createMenu(String namaMenu, String deskripsi, String tanggalSaji, String gizi, int harga) async {
    final url = Uri.parse('$baseUrl/sppg/menus');

    try {
      final headers = await AuthService().getHeaders();
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode({
          'nama_menu': namaMenu,
          'deskripsi': deskripsi,
          'tanggal_saji': tanggalSaji,
          'gizi': gizi,
          'harga': harga,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Gagal menyimpan menu ke server');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan jaringan: $e');
    }
  }

  Future<bool> updateMenu(int id, String namaMenu, String deskripsi, String tanggalSaji, String gizi, int harga) async {
    final url = Uri.parse('$baseUrl/sppg/menus/$id');

    try {
      final headers = await AuthService().getHeaders();
      final response = await http.put(
        url,
        headers: headers,
        body: json.encode({
          'nama_menu': namaMenu,
          'deskripsi': deskripsi,
          'tanggal_saji': tanggalSaji,
          'gizi': gizi,
          'harga': harga,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Gagal memperbarui menu');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan jaringan: $e');
    }
  }
}