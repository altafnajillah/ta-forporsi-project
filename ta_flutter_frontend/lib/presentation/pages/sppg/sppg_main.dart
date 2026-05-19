import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/presentation/pages/profile_page.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/app_drawer.dart';
import 'sppg_dashboard.dart';
import 'view_requests_screen.dart';
import 'manage_menu_screen.dart';
import 'forecasting_screen.dart';

class SppgMain extends StatefulWidget {
  const SppgMain({super.key});

  @override
  State<SppgMain> createState() => _SppgMainState();
}

class _SppgMainState extends State<SppgMain> {
  int _selectedIndex = 0;

  final List<DrawerItem> _menuItems = [
    DrawerItem(title: 'Dasbor', icon: Icons.dashboard, screen: const SppgDashboard()),
    DrawerItem(title: 'Permintaan Porsi', icon: Icons.list_alt, screen: const ViewRequestsScreen()),
    DrawerItem(title: 'Kelola Menu', icon: Icons.restaurant_menu, screen: const ManageMenuScreen()),
    DrawerItem(title: 'Peramalan', icon: Icons.trending_up, screen: const SppgForecastingScreen()),
    DrawerItem(title: 'Pengaturan', icon: Icons.settings, screen: const ProfilePage()),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      title: 'SPPG - ${_menuItems[_selectedIndex].title}',
      drawer: AppDrawer(
        roleName: 'SPPG',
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
