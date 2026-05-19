import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/presentation/pages/admin/admin_main.dart';
import 'package:ta_flutter_frontend/presentation/pages/sekolah/sekolah_main.dart';
import 'package:ta_flutter_frontend/presentation/pages/sppg/sppg_main.dart';
import '../../data/services/api_service.dart';
import '../../data/services/auth_storage_service.dart';
import 'welcome_page.dart';
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  final _apiService = ApiService();
  final _authStorage = AuthStorageService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // 1. Health Check
    final isApiHealthy = await _apiService.healthCheck();

    if (!mounted) return;

    if (!isApiHealthy) {
      _showErrorDialog('Gagal terhubung ke server. Silakan coba lagi nanti.');
      return;
    }

    // 2. Auth Check (Persistent Login)
    final isLoggedIn = await _authStorage.isLoggedIn();

    if (isLoggedIn) {
      final role = await _authStorage.getRole();
      if (mounted && role != null) {
        _navigateToRoleDashboard(role);
      } else {
        _navigateToWelcome();
      }
    } else {
      _navigateToWelcome();
    }
  }

  void _navigateToRoleDashboard(String role) {
    Widget targetPage;
    if (role == 'admin_pemerintah') {
      targetPage = const AdminMain();
    } else if (role == 'admin_sekolah') {
      targetPage = const SekolahMain();
    } else if (role == 'admin_sppg') {
      targetPage = const SppgMain();
    } else {
      _navigateToWelcome();
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => targetPage),
    );
  }

  void _navigateToWelcome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const WelcomePage()),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Koneksi Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _initializeApp(); // Retry
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // FlutterLogo(size: 100),
            Image.asset('assets/images/logo.png', width: 100),
            SizedBox(height: 24),
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Memeriksa koneksi...'),
          ],
        ),
      ),
    );
  }
}
