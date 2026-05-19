import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import 'auth_storage_service.dart';

class DashboardService {
  final String _baseUrl = AppConfig.baseUrl;
  final AuthStorageService _authStorage = AuthStorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>?> getAdminDashboard() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/pemerintah/dashboard'), headers: await _getHeaders());
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getSekolahDashboard() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/sekolah/dashboard'), headers: await _getHeaders());
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getSppgDashboard() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/sppg/dashboard'), headers: await _getHeaders());
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
