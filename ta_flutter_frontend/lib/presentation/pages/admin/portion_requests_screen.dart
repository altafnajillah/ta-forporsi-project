import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/admin/request_service.dart';
import 'package:ta_flutter_frontend/utils/date_helper.dart';

class PortionRequestsScreen extends StatefulWidget {
  const PortionRequestsScreen({super.key});

  @override
  State<PortionRequestsScreen> createState() => _PortionRequestsScreenState();
}

class _PortionRequestsScreenState extends State<PortionRequestsScreen> {
  final RequestService _service = RequestService();

  List<dynamic> _requestsData = [];
  bool _isLoading = true;

  String _searchQuery = '';
  DateTime? _selectedDate; // Bisa null jika tidak ada filter tanggal
  int _rowsPerPage = PaginatedDataTable.defaultRowsPerPage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.fetchPortionRequests();
      setState(() {
        _requestsData = data;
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

  // Fungsi pemilih tanggal (Date Picker)
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateHelper.nowWita(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Fungsi untuk memfilter data berdasarkan Pencarian (Sekolah) dan Tanggal
  List<dynamic> get _filteredData {
    return _requestsData.where((req) {
      // Filter Pencarian
      final schoolName =
          req['school']?['nama_sekolah']?.toString().toLowerCase() ?? '';
      bool matchSearch = schoolName.contains(_searchQuery.toLowerCase());

      // Filter Tanggal
      bool matchDate = true;
      if (_selectedDate != null) {
        final formattedDate =
            "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}";
        matchDate = req['tanggal'] == formattedDate;
      }

      return matchSearch && matchDate;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredData = _filteredData;
    final DataTableSource source = _RequestDataTableSource(data: filteredData);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Permintaan Jumlah Porsi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              IconButton(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                tooltip: 'Muat Ulang',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              // Field Pencarian Sekolah
              Expanded(
                flex: 2,
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari Nama Sekolah',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Tombol Pemilih Tanggal
              Expanded(
                flex: 1,
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(context),
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _selectedDate != null
                        ? "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}"
                        : "Filter Tanggal",
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              // Tombol Reset Tanggal (Muncul jika ada tanggal yang dipilih)
              if (_selectedDate != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => setState(() => _selectedDate = null),
                  icon: const Icon(Icons.clear, color: Colors.red),
                  tooltip: 'Hapus Filter Tanggal',
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          // Tabel Paginate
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
                    DataColumn(label: Text('Tanggal')),
                    DataColumn(label: Text('Jumlah Porsi')),
                    DataColumn(label: Text('Catatan')),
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

// Class khusus untuk mengelola sumber data PaginatedDataTable
class _RequestDataTableSource extends DataTableSource {
  final List<dynamic> data;

  _RequestDataTableSource({required this.data});

  @override
  DataRow? getRow(int index) {
    if (index >= data.length) return null;
    final row = data[index];

    // Mengekstrak data dari JSON sesuai struktur response
    final schoolName = row['school']?['nama_sekolah'] ?? '-';
    final tanggal = row['tanggal'] ?? '-';
    final jumlahPorsi = row['jumlah_porsi'] ?? 0;
    final catatan = row['catatan'] ?? '-';

    return DataRow(
      cells: [
        DataCell(Text(schoolName.toString())),
        DataCell(Text(DateHelper.formatSingkat(tanggal.toString()))),
        DataCell(Text(jumlahPorsi.toString())),
        DataCell(Text(catatan.toString())),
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
