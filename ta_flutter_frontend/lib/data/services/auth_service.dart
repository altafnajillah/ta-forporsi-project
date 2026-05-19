import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import '../models/user_model.dart';
import 'auth_storage_service.dart';

class AuthService {
  final String _baseUrl = AppConfig.baseUrl;
  final AuthStorageService _authStorage = AuthStorageService();
  static String? _cachedUserName;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final token = data['data']['token'];
        final user = User.fromJson(data['data']['user']);
        
        await _authStorage.saveTokenAndRole(token, user.role);

        return {
          'success': true,
          'user': user,
          'token': token,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'An error occurred. Please check your connection.',
      };
    }
  }

  Future<bool> logout() async {
    try {
      final token = await _authStorage.getToken();
      
      if (token != null) {
        await http.post(
          Uri.parse('$_baseUrl/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }
      
      await _authStorage.clearAll();
      return true;
    } catch (e) {
      await _authStorage.clearAll();
      return false;
    }
  }

  Future<Map<String, String>> getHeaders() async {
    final AuthStorageService authStorage = AuthStorageService();
    final token = await authStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<User?> getUser() async {
    try {
      final token = await _authStorage.getToken();
      
      if (token != null) {
        final response = await http.get(
          Uri.parse('$_baseUrl/user'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );

        final data = jsonDecode(response.body);

        if (response.statusCode == 200 && data['success'] == true) {
          final user = User.fromJson(data['data']);
          return user;
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<String> getCachedUserName() async {
    if (_cachedUserName != null) {
      return _cachedUserName!;
    }
    
    final user = await getUser();
    _cachedUserName = user?.name ?? 'User Name';
    return _cachedUserName!;
  }

  Future<Map<String, dynamic>> updateProfile(String token, {String? name, String? password}) async {
    try {
      final body = <String, dynamic>{};
      if (name != null && name.isNotEmpty) body['name'] = name;
      if (password != null && password.isNotEmpty) body['password'] = password;

      final response = await http.put(
        Uri.parse('$_baseUrl/profile'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      return json.decode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Gagal memperbarui profil: $e'};
    }
  }

  Future<String?> getUserName() async {
    final user = await getUser();
    return user?.name;
  }

  Future<void> saveUserName(String token, String name) async {
    await _authStorage.saveTokenAndRole(token, name);
  }
}
