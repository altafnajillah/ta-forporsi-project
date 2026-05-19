import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/presentation/pages/profile_page.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/app_drawer.dart';
import 'sekolah_dashboard.dart';
import 'request_portion_screen.dart';
import 'attendance_screen.dart';
import 'forecasting_screen.dart';

class SekolahMain extends StatefulWidget {
  const SekolahMain({super.key});

  @override
  State<SekolahMain> createState() => _SekolahMainState();
}

class _SekolahMainState extends State<SekolahMain> {
  int _selectedIndex = 0;

  late final List<DrawerItem> _menuItems;

  @override
  void initState() {
    super.initState();
    _menuItems = [
      DrawerItem(
        title: 'Dasbor',
        icon: Icons.dashboard,
        screen: SekolahDashboard(
          onNavigateToAttendance: () {
            setState(() {
              _selectedIndex = 1; // Pindah ke tab Kehadiran
            });
          },
        ),
      ),
      DrawerItem(title: 'Kehadiran', icon: Icons.people, screen: const AttendanceScreen()),
      DrawerItem(title: 'Peramalan', icon: Icons.trending_up, screen: const SekolahForecastingScreen()),
      DrawerItem(title: 'Ajukan Porsi', icon: Icons.fastfood, screen: const RequestPortionScreen()),
      DrawerItem(title: 'Pengaturan', icon: Icons.settings, screen: const ProfilePage()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      title: 'Sekolah - ${_menuItems[_selectedIndex].title}',
      drawer: AppDrawer(
        roleName: 'Sekolah',
        items: _menuItems,
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      child: _menuItems[_selectedIndex].screen,
    );
  }
}
