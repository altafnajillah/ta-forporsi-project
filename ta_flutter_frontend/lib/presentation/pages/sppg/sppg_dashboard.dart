import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/presentation/pages/sppg/manage_menu_screen.dart';
import '../../../data/services/dashboard_service.dart';

class SppgDashboard extends StatefulWidget {
  final VoidCallback? onNavigateToMenu;

  const SppgDashboard({super.key, this.onNavigateToMenu});

  @override
  State<SppgDashboard> createState() => _SppgDashboardState();
}

class _SppgDashboardState extends State<SppgDashboard> {
  final DashboardService _dashboardService = DashboardService();
  Map<String, dynamic>? _data;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final data = await _dashboardService.getSppgDashboard();
    if (mounted) {
      setState(() {
        _data = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_data == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Gagal memuat data dashboard.'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _fetchData, child: const Text('Coba Lagi')),
          ],
        ),
      );
    }

    final totalPermintaan = _data!['total_permintaan']?.toString() ?? '0';
    final jumlahSekolah = _data!['jumlah_sekolah']?.toString() ?? '0';
    final isMenuReportedToday = _data!['is_menu_reported_today'] == true;
    final permintaanTerbaru = _data!['permintaan_terbaru'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            color: Theme.of(context).colorScheme.primary,
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Permintaan',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.lunch_dining,
                        size: 32,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    totalPermintaan,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Porsi',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jumlah Sekolah',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.school,
                        size: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    jumlahSekolah,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text("Sekolah", style: Theme.of(context).textTheme.titleSmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (!isMenuReportedToday) ...[
            InkWell(
              onTap: () {
                if (widget.onNavigateToMenu != null) {
                  widget.onNavigateToMenu!();
                } else {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageMenuScreen())).then((_) => _fetchData());
                }
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Anda belum menambahkan menu untuk hari ini. Klik di sini untuk menambahkan.',
                        style: TextStyle(
                          color: Colors.orange.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.orange.shade800),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Permintaan Terbaru', style: Theme.of(context).textTheme.titleLarge),
                  const Divider(),
                  if (permintaanTerbaru.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: Text('Belum ada permintaan porsi untuk hari ini.')),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: permintaanTerbaru.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final req = permintaanTerbaru[index];
                        return ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.school)),
                          title: Text(req['school_name'] ?? 'Sekolah'), 
                          trailing: Text('${req['jumlah_porsi'] ?? 0} porsi', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        );
                      },
                    ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
