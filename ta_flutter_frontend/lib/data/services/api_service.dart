import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';

class ApiService {
  final String _baseUrl = AppConfig.baseUrl;

  Future<bool> healthCheck() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/health')).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
