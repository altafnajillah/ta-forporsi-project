import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/presentation/pages/admin/portion_requests_screen.dart';
import 'package:ta_flutter_frontend/presentation/pages/profile_page.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/app_drawer.dart';
import 'admin_dashboard.dart';
import 'manage_users_screen.dart';
import 'attendance_screen.dart';
import 'forecasting_config_screen.dart';

class AdminMain extends StatefulWidget {
  const AdminMain({super.key});

  @override
  State<AdminMain> createState() => _AdminMainState();
}

class _AdminMainState extends State<AdminMain> {
  int _selectedIndex = 0;

  final List<DrawerItem> _menuItems = [
    DrawerItem(title: 'Dasbor', icon: Icons.dashboard, screen: const AdminDashboard()),
    DrawerItem(title: 'Kelola Pengguna', icon: Icons.manage_accounts, screen: const ManageUsersScreen()),
    DrawerItem(title: 'Data Kehadiran', icon: Icons.fact_check, screen: const AttendanceScreen()),
    DrawerItem(title: 'Peramalan', icon: Icons.show_chart, screen: const ForecastingConfigScreen()),
    DrawerItem(title: 'Permintaan Porsi', icon: Icons.fastfood, screen: const PortionRequestsScreen()),
    DrawerItem(title: 'Pengaturan', icon: Icons.settings, screen: const ProfilePage()),
  ];

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      title: 'Admin - ${_menuItems[_selectedIndex].title}',
      drawer: AppDrawer(
        roleName: 'Admin',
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
