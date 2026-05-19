import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/sekolah/attendance_service.dart';
import 'package:ta_flutter_frontend/utils/date_helper.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _formKey = GlobalKey<FormState>();

  // Instansiasi Service
  final AttendanceService _attendanceService = AttendanceService();

  final TextEditingController _attendanceController = TextEditingController();

  DateTime? _selectedDate;
  int _attendancesAmount = 0;
  int _rowsPerPage = 5;
  int _maxSiswa = 0;
  bool _isLoading = false;

  List<Map<String, dynamic>> _attendanceHistory = [];
  late _AttendanceDataSource _dataSource;

  @override
  void initState() {
    super.initState();
    _dataSource = _AttendanceDataSource([], context, _editData);
    _fetchData();
    _fetchSchoolInfo();
  }

  @override
  void dispose() {
    _attendanceController.dispose();
    super.dispose();
  }

  Future<void> _fetchSchoolInfo() async {
    try {
      final maxSiswa = await _attendanceService.fetchMaxSiswa();
      if (maxSiswa != null && mounted) {
        setState(() => _maxSiswa = maxSiswa);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  bool _isDateAlreadyExists() {
    if (_selectedDate == null) return false;
    final String formattedDate = _selectedDate!.toLocal().toString().split(
      ' ',
    )[0];
    return _attendanceHistory.any((item) => item['date'] == formattedDate);
  }

  // --- FUNGSI GET DATA ---
  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _attendanceService.fetchAttendances();
      if (mounted) {
        setState(() {
          _attendanceHistory = data;
          _dataSource.updateData(_attendanceHistory);
        });
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- FUNGSI SIMPAN DATA (POST) ---
  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) {
        _showError('Harap pilih tanggal terlebih dahulu.');
      }
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final String formattedDate = _selectedDate!.toLocal().toString().split(
        ' ',
      )[0];

      final success = await _attendanceService.createAttendance(
        formattedDate,
        _attendancesAmount,
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kehadiran $_attendancesAmount siswa pada tanggal $formattedDate dicatat.',
            ),
          ),
        );
        _formKey.currentState?.reset();
        setState(() => _selectedDate = null);

        await _fetchData(); // Refresh data
      } else {
        _showError('Gagal menyimpan data ke server');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // --- FUNGSI EDIT DATA (PUT/PATCH) ---
  Future<void> _editData(int id, String newDate, int newTotal) async {
    setState(() => _isLoading = true);

    try {
      final success = await _attendanceService.updateAttendance(
        id,
        newDate,
        newTotal,
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data kehadiran berhasil diperbarui.')),
        );
        await _fetchData(); // Refresh tabel setelah berhasil edit
      } else {
        _showError('Gagal memperbarui data di server');
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    // Menghilangkan awalan "Exception: " jika ada karena lemparan dari service
    final cleanMessage = message.replaceAll('Exception: ', '');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(cleanMessage), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Menambahkan variabel disableSubmit persis seperti di RequestPortionScreen
    final bool disableSubmit = _isDateAlreadyExists() || _selectedDate == null;

    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Formulir Data Kehadiran',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateHelper.nowWita(),
                              firstDate: DateHelper.nowWita().subtract(
                                const Duration(days: 30),
                              ),
                              lastDate: DateHelper.nowWita(),
                            );
                            if (date != null) {
                              setState(() => _selectedDate = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Tanggal',
                              border: const OutlineInputBorder(),
                              // Menambahkan errorText langsung di InputDecorator
                              errorText: _isDateAlreadyExists()
                                  ? 'Kehadiran untuk tanggal ini sudah dibuat!'
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _selectedDate == null
                                      ? 'Pilih Tanggal'
                                      : '${_selectedDate!.toLocal()}'.split(
                                          ' ',
                                        )[0],
                                ),
                                const Icon(Icons.calendar_today, size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _attendanceController,
                          decoration: InputDecoration(
                            labelText: 'Jumlah Kehadiran',
                            border: const OutlineInputBorder(),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: TextButton(
                                onPressed: () {
                                  _attendanceController.text = _maxSiswa
                                      .toString();
                                },
                                child: const Text('Maks'),
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Harap isi jumlah kehadiran';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Masukkan angka yang valid';
                            }
                            if (int.parse(value) > _maxSiswa) {
                              return 'Melebihi jumlah siswa ($_maxSiswa)';
                            }
                            return null;
                          },
                          onSaved: (value) =>
                              _attendancesAmount = int.parse(value!),
                        ),
                        const SizedBox(height: 24),
                        
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            // Menerapkan logika disable identik dengan portion
                            onPressed: disableSubmit || _isLoading
                                ? null
                                : _saveData,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Kirim Kehadiran'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PaginatedDataTable(
                header: Text('Riwayat Kehadiran',
                style: Theme.of(context).textTheme.titleLarge,),
                columns: const [
                  DataColumn(label: Text('Tanggal')),
                  DataColumn(label: Text('Total Kehadiran')),
                  DataColumn(label: Text('Aksi')),
                ],
                source: _dataSource,
                rowsPerPage: _rowsPerPage,
                availableRowsPerPage: const [5, 10, 20],
                onRowsPerPageChanged: (value) {
                  if (value != null) setState(() => _rowsPerPage = value);
                },
                sortColumnIndex: 0,
                sortAscending: false,
              ),
            ],
          );
  }
}

class _AttendanceDataSource extends DataTableSource {
  List<Map<String, dynamic>> _data;
  final BuildContext context;
  final Function(int id, String newDate, int newTotal) onEditData;

  _AttendanceDataSource(this._data, this.context, this.onEditData);

  void updateData(List<Map<String, dynamic>> newData) {
    _data = newData;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    final today = DateHelper.todayWita();
    if (index >= _data.length) return null;
    final item = _data[index];
    final isTodayDate = DateTime.parse(item['date']).isAtSameMomentAs(today);

    return DataRow(
      cells: [
        DataCell(Text(DateHelper.formatTerbilang(item['date']))),
        DataCell(Text('${item['total']} Siswa')),
        DataCell(
          IconButton(
            onPressed: () => isTodayDate ? _showEditDialog(item) : null,
            icon: Icon(
              Icons.edit,
              color: isTodayDate ? Theme.of(context).colorScheme.primary : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;

  void _showEditDialog(Map<String, dynamic> item) {
    final formKey = GlobalKey<FormState>();

    DateTime selectedDate = DateTime.parse(item['date']);
    int editedTotal = item['total'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Edit Data Kehadiran'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 24),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal',
                        border: OutlineInputBorder(),
                        enabled: false,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate.toLocal().toString().split(' ')[0],
                            style: const TextStyle(color: Colors.grey),
                          ),
                          const Icon(
                            Icons.calendar_today,
                            size: 20,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: editedTotal.toString(),
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Kehadiran',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Harap isi jumlah kehadiran';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Masukkan angka yang valid';
                        }
                        return null;
                      },
                      onSaved: (value) => editedTotal = int.parse(value!),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      Navigator.pop(context);

                      final String newDate = selectedDate
                          .toLocal()
                          .toString()
                          .split(' ')[0];
                      onEditData(item['id'], newDate, editedTotal);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}