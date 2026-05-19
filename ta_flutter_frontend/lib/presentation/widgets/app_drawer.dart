import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/auth_service.dart';
import 'package:ta_flutter_frontend/presentation/pages/login_page.dart';

class DrawerItem {
  final String title;
  final IconData icon;
  final Widget screen;

  DrawerItem({required this.title, required this.icon, required this.screen});
}

class AppDrawer extends StatefulWidget {
  final String roleName;
  final List<DrawerItem> items;
  final int selectedIndex;
  final Function(int) onItemSelected;

  const AppDrawer({
    super.key,
    required this.roleName,
    required this.items,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  late Future<String> _userNameFuture;

  @override
  void initState() {
    super.initState();
    _userNameFuture = _fetchUserName();
  }

  Future<String> _fetchUserName() async {
    final authService = AuthService();
    return await authService.getUserName() ?? 'User Name';
  }

  void _logout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah Anda yakin ingin keluar?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final authService = AuthService();
    await authService.logout();
    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero, // 1. Tambahkan ini untuk menghilangkan garis/gap bawah
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
            ),
            child: Row(
              children: [
                const Icon(Icons.account_circle, size: 48),
                const SizedBox(width: 16),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<String>(
                      future: _userNameFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const CircularProgressIndicator();
                        }
                        return Text(
                          snapshot.data ?? 'User Name',
                          style: Theme.of(context).textTheme.titleMedium,
                        );
                      },
                    ),
                    Text(
                      widget.roleName,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 8.0), // Opsional: jarak sedikit dari header
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                return Padding(
                  // 2. Tambahkan padding horizontal agar rounded corner tidak menempel ke tepi Drawer
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  child: ListTile(
                    // 3. Tambahkan shape untuk membuat sudut membulat
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0), 
                    ),
                    leading: Icon(item.icon),
                    title: Text(item.title),
                    selected: widget.selectedIndex == index,
                    selectedTileColor: Theme.of(context).colorScheme.secondary, // Sedikit transparan biasanya lebih bagus, sesuaikan seleramu
                    onTap: () {
                      if (MediaQuery.of(context).size.width < 800) {
                        Navigator.pop(context);
                      }
                      widget.onItemSelected(index);
                    },
                  ),
                );
              },
            ),
          ),
          // const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                _logout(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
