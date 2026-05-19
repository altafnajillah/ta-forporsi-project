import 'package:flutter/material.dart';
import 'attendance_screen.dart';
import '../../../data/services/dashboard_service.dart';

class SekolahDashboard extends StatefulWidget {
  final VoidCallback? onNavigateToAttendance;

  const SekolahDashboard({super.key, this.onNavigateToAttendance});

  @override
  State<SekolahDashboard> createState() => _SekolahDashboardState();
}

class _SekolahDashboardState extends State<SekolahDashboard> {
  final DashboardService _dashboardService = DashboardService();
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  late _HistoryDataSource _dataSource;

  @override
  void initState() {
    super.initState();
    _dataSource = _HistoryDataSource([]);
    _fetchData();
  }

  Future<void> _fetchData() async {
    final data = await _dashboardService.getSekolahDashboard();
    if (mounted) {
      setState(() {
        _data = data;
        if (data != null && data['riwayat'] != null) {
          final List<dynamic> riwayat = data['riwayat'];
          final historyData = riwayat.map((e) => _HistoryData(
            e['tanggal'].toString(),
            int.tryParse(e['kehadiran'].toString()) ?? 0,
            int.tryParse(e['jatah_porsi'].toString()) ?? 0,
            e['status'].toString()
          )).toList();
          _dataSource = _HistoryDataSource(historyData);
        }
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

    final jatahHariIni = _data!['jatah_hari_ini']?.toString() ?? '0';
    final kehadiranTerakhir = _data!['kehadiran_kemarin']?.toString() ?? '0';
    final rataRataKehadiran = _data!['rata_rata_kehadiran']?.toString() ?? '0';
    final isAttendanceReportedToday = _data!['is_attendance_reported_today'] == true;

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
                        isAttendanceReportedToday ? 'Jatah Besok' : 'Jatah Hari Ini',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.fastfood,
                        size: 32,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    jatahHariIni,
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
                        'Kehadiran Terakhir',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.history,
                        size: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kehadiranTerakhir,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text("Siswa", style: Theme.of(context).textTheme.titleSmall),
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
                        'Rata-rata Kehadiran',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Icon(
                        Icons.analytics,
                        size: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rataRataKehadiran,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Siswa',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (!isAttendanceReportedToday) ...[
            InkWell(
              onTap: () {
                if (widget.onNavigateToAttendance != null) {
                  widget.onNavigateToAttendance!();
                } else {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen())).then((_) => _fetchData());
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
                        'Anda belum melaporkan kehadiran siswa hari ini. Klik di sini untuk melaporkan.',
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
          SizedBox(
            width: double.infinity,
            child: PaginatedDataTable(
              header: Text(
                'Riwayat Kehadiran & Porsi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              columns: const [
                DataColumn(label: Text('Tanggal')),
                DataColumn(label: Text('Kehadiran')),
                DataColumn(label: Text('Jatah Porsi')),
                DataColumn(label: Text('Status')),
              ],
              source: _dataSource,
              rowsPerPage: 5,
              columnSpacing: 20,
              horizontalMargin: 20,
              showCheckboxColumn: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryData {
  final String date;
  final int attendance;
  final int portion;
  final String status;

  _HistoryData(this.date, this.attendance, this.portion, this.status);
}

class _HistoryDataSource extends DataTableSource {
  final List<_HistoryData> _data;
  
  _HistoryDataSource(this._data);

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;
    final item = _data[index];
    return DataRow(cells: [
      DataCell(Text(item.date)),
      DataCell(Text(item.attendance.toString())),
      DataCell(Text(item.portion.toString())),
      DataCell(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: item.status == 'Sesuai' ? Colors.green.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            item.status,
            style: TextStyle(
              color: item.status == 'Sesuai' ? Colors.green[800] : Colors.orange[800],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _data.length;

  @override
  int get selectedRowCount => 0;
}
