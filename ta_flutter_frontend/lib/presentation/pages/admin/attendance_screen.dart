import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/admin/attendance_service.dart';
import 'package:ta_flutter_frontend/utils/date_helper.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final AttendanceService _service = AttendanceService();

  List<dynamic> _attendanceData = [];
  bool _isLoading = true;
  String _searchQuery = '';
  int _rowsPerPage = PaginatedDataTable.defaultRowsPerPage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.fetchAttendances();
      setState(() {
        _attendanceData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  // Fungsi untuk memfilter data berdasarkan pencarian Nama Sekolah
  List<dynamic> get _filteredData {
    if (_searchQuery.isEmpty) return _attendanceData;

    return _attendanceData.where((data) {
      final namaSekolah = data['school']['nama_sekolah']
          .toString()
          .toLowerCase();
      return namaSekolah.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _showDetailDialog(int schoolId, String namaSekolah) {
    // State lokal untuk rowsPerPage di dalam dialog
    int detailRowsPerPage = 5;

    showDialog(
      context: context,
      builder: (context) {
        // Gunakan StatefulBuilder agar kita bisa melakukan setState khusus untuk dialog ini
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Detail Kehadiran - $namaSekolah'),
              content: SizedBox(
                width: double.maxFinite,
                child: FutureBuilder<List<dynamic>>(
                  future: _service.fetchAttendanceDetail(schoolId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        height: 200,
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }

                    final detailData = snapshot.data ?? [];

                    if (detailData.isEmpty) {
                      return const SizedBox(
                        height: 100,
                        child: Center(child: Text('Tidak ada data riwayat.')),
                      );
                    }

                    // Inisialisasi source untuk PaginatedDataTable detail
                    final detailSource = _AttendanceDetailDataTableSource(data: detailData);

                    return SingleChildScrollView(
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          cardTheme: const CardThemeData(
                            elevation: 0,
                            margin: EdgeInsets.zero,
                          ),
                        ),
                        child: PaginatedDataTable(
                          source: detailSource,
                          rowsPerPage: detailRowsPerPage,
                          availableRowsPerPage: const [5, 10, 15],
                          onRowsPerPageChanged: (value) {
                            if (value != null) {
                              setStateDialog(() {
                                detailRowsPerPage = value;
                              });
                            }
                          },
                          columns: const [
                            DataColumn(label: Text('Tanggal')),
                            DataColumn(label: Text('Jumlah Hadir')),
                            DataColumn(label: Text('Keterangan')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredData = _filteredData;
    final DataTableSource source = _AttendanceDataTableSource(
      data: filteredData,
      onViewDetail: (id, nama) => _showDetailDialog(id, nama),
      context: context,
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Data Absensi Sekolah',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(width: 24),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari berdasarkan Nama Sekolah',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                tooltip: 'Muat Ulang Data',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: SizedBox(
                width: double.infinity,
                child: PaginatedDataTable(
                  source: source,
                  rowsPerPage: _rowsPerPage,
                  availableRowsPerPage: const [5, 10, 20],
                  onRowsPerPageChanged: (value) {
                    setState(() {
                      _rowsPerPage = value ?? 5;
                    });
                  },
                  columns: const [
                    DataColumn(label: Text('Nama Sekolah')),
                    DataColumn(label: Text('Total Siswa')),
                    DataColumn(label: Text('h+3')),
                    DataColumn(label: Text('h+2')),
                    DataColumn(label: Text('h+1')),
                    DataColumn(label: Text('Aksi')),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- SUMBER DATA UNTUK TABEL UTAMA ---
class _AttendanceDataTableSource extends DataTableSource {
  final List<dynamic> data;
  final Function(int, String) onViewDetail;
  final BuildContext context;

  _AttendanceDataTableSource({
    required this.data,
    required this.onViewDetail,
    required this.context,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= data.length) return null;
    final row = data[index];

    final schoolInfo = row['school'];
    final String namaSekolah = schoolInfo != null ? schoolInfo['nama_sekolah'] : '-';
    final String totalSiswa = schoolInfo != null ? schoolInfo['jumlah_siswa_total'].toString() : '0';

    final List<dynamic> attendances = row['latest_attendances'] ?? [];

    final String h1 = attendances.isNotEmpty ? attendances[0]['jumlah_hadir'].toString() : '-';
    final String h2 = attendances.length > 1 ? attendances[1]['jumlah_hadir'].toString() : '-';
    final String h3 = attendances.length > 2 ? attendances[2]['jumlah_hadir'].toString() : '-';

    return DataRow(
      cells: [
        DataCell(Text(namaSekolah)),
        DataCell(Text(totalSiswa)),
        DataCell(Text(h3)),
        DataCell(Text(h2)),
        DataCell(Text(h1)),
        DataCell(
          IconButton(
            onPressed: () => onViewDetail(schoolInfo['id'], namaSekolah),
            icon: Icon(
              Icons.visibility,
              color: Theme.of(context).colorScheme.primary,
            ),
            tooltip: 'Detail',
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => data.length;

  @override
  int get selectedRowCount => 0;
}

// --- SUMBER DATA UNTUK TABEL DETAIL (BARU) ---
class _AttendanceDetailDataTableSource extends DataTableSource {
  final List<dynamic> data;

  _AttendanceDetailDataTableSource({required this.data});

  @override
  DataRow? getRow(int index) {
    if (index >= data.length) return null;
    final item = data[index];

    return DataRow(
      cells: [
        DataCell(Text(DateHelper.formatTerbilang(item['tanggal']))),
        DataCell(Text(item['jumlah_hadir'].toString())),
        DataCell(Text(item['keterangan'] ?? '-')),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => data.length;

  @override
  int get selectedRowCount => 0;
}