import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/admin/forecasting_config_service.dart';
import 'package:ta_flutter_frontend/utils/date_helper.dart';

class ForecastingConfigScreen extends StatefulWidget {
  const ForecastingConfigScreen({super.key});

  @override
  State<ForecastingConfigScreen> createState() =>
      _ForecastingConfigScreenState();
}

class _ForecastingConfigScreenState extends State<ForecastingConfigScreen> {
  final ForecastingConfigService _service = ForecastingConfigService();

  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _bufferController = TextEditingController();

  bool _isLoading = true;
  int? _configId;
  List<dynamic> _historyData = [];

  DateTime _selectedDate = DateHelper.nowWita().subtract(const Duration(days: 1));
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
      final response = await _service.fetchForecastingData();
      if (response['success'] == true) {
        final config = response['config']['data'][0];

        setState(() {
          _configId = config['id'];
          _valueController.text = config['value'].toString();
          _bufferController.text = config['buffer_percentage'].toString();
          _historyData = response['results']['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  Future<void> _handleUpdateConfig() async {
    if (_configId == null) return;

    final success = await _service.updateForecastConfig(
      _configId!,
      double.parse(_bufferController.text),
      int.parse(_valueController.text),
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfigurasi berhasil diperbarui!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui konfigurasi')),
      );
    }
  }

  String get _formattedSelectedDate {
    return "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
  }

  List<dynamic> get _filteredData {
    return _historyData.where((data) {
      bool matchDate = data['tanggal_prediksi'] == _formattedSelectedDate;
      bool matchSearch = data['school']['nama_sekolah']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      return matchDate && matchSearch;
    }).toList();
  }

  void _showConfigDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfigurasi Peramalan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: 'Banyak Hari (Value)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bufferController,
              decoration: const InputDecoration(
                labelText: 'Buffer Percentage (%)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: _handleUpdateConfig,
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredData = _filteredData;
    final DataTableSource source = _ForecastingDataTableSource(
      data: filteredData,
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Historis Peramalan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: _showConfigDialog,
                icon: const Icon(Icons.settings),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2026),
                    lastDate: DateHelper.nowWita().subtract(const Duration(days: 1)),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(DateHelper.formatSingkat(_formattedSelectedDate)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari Nama Sekolah',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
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
                  onRowsPerPageChanged: (v) =>
                      setState(() => _rowsPerPage = v ?? 5),
                  columns: const [
                    DataColumn(label: Text('Nama Sekolah')),
                    DataColumn(label: Text('Peramalan')),
                    DataColumn(label: Text('Aktual')), // Kolom dikembalikan
                    DataColumn(label: Text('Status')),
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

class _ForecastingDataTableSource extends DataTableSource {
  final List<dynamic> data;

  _ForecastingDataTableSource({required this.data});

  @override
  DataRow? getRow(int index) {
    if (index >= data.length) return null;
    final row = data[index];

    // Mengambil nama sekolah
    final String namaSekolah = row['school']['nama_sekolah'] ?? '-';

    // Mengambil nilai peramalan (prediksi) dan aktual (kehadiran)
    final int peramalan = row['nilai_prediksi'] ?? 0;

    // Cek null safety jika sewaktu-waktu data attendance kosong
    final int aktual = row['attendance'] != null
        ? (row['attendance']['jumlah_hadir'] ?? 0)
        : 0;

    // Logika Status: Terpenuhi jika Porsi yang Diramal >= Jumlah Aktual Kehadiran
    final bool isTerpenuhi = peramalan >= aktual;

    return DataRow(
      cells: [
        DataCell(Text(namaSekolah)),
        DataCell(Text(peramalan.toString())),
        DataCell(Text(aktual.toString())),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isTerpenuhi
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.red.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isTerpenuhi ? 'Terpenuhi' : 'Tidak Terpenuhi',
              style: TextStyle(
                color: isTerpenuhi ? Colors.green[800] : Colors.red[800],
                fontWeight: FontWeight.bold,
              ),
            ),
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
