import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/sekolah/portion_service.dart';
import 'package:ta_flutter_frontend/utils/date_helper.dart';

class RequestPortionScreen extends StatefulWidget {
  const RequestPortionScreen({super.key});

  @override
  State<RequestPortionScreen> createState() => _RequestPortionScreenState();
}

class _RequestPortionScreenState extends State<RequestPortionScreen> {
  final _formKey = GlobalKey<FormState>();

  // Instansiasi Service
  final PortionService _portionService = PortionService();

  // Controllers
  final TextEditingController _portionController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();

  DateTime? _selectedDate;
  int _rowsPerPage = 5;
  int _maxSiswa = 0;
  bool _isLoading = false;

  List<Map<String, dynamic>> _requestHistory = [];
  late _RequestDataSource _dataSource;

  @override
  void initState() {
    super.initState();
    _dataSource = _RequestDataSource([], _openEditDialog, context);
    _loadInitialData();
  }

  @override
  void dispose() {
    _portionController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  // Helper untuk memanggil data saat inisialisasi
  Future<void> _loadInitialData() async {
    await Future.wait([_fetchSchoolInfo(), _fetchPortionRequests()]);
  }

  Future<void> _fetchSchoolInfo() async {
    try {
      final maxSiswa = await _portionService.fetchMaxSiswa();
      if (maxSiswa != null && mounted) {
        setState(() => _maxSiswa = maxSiswa);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _fetchPortionRequests() async {
    setState(() => _isLoading = true);
    try {
      final requests = await _portionService.fetchPortionRequests();
      if (mounted) {
        setState(() {
          _requestHistory = requests;
          _dataSource.updateData(_requestHistory);
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitNewData() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) return;

    setState(() => _isLoading = true);

    final String tanggal = _selectedDate!.toLocal().toString().split(' ')[0];
    final Map<String, dynamic> body = {
      'tanggal': tanggal,
      'jumlah_porsi': _portionController.text,
      'catatan': _catatanController.text,
    };

    try {
      final success = await _portionService.createPortionRequest(body);

      if (success) {
        _resetForm();
        await _fetchPortionRequests(); // Refresh data
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permintaan porsi berhasil dikirim.')),
          );
        }
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetForm() {
    setState(() {
      _selectedDate = null;
      _portionController.clear();
      _catatanController.clear();
    });
  }

  bool get _isDateAlreadyRequested {
    if (_selectedDate == null) return false;
    final String dateStr = _selectedDate!.toLocal().toString().split(' ')[0];
    return _requestHistory.any((req) => req['tanggal'] == dateStr);
  }

  void _openEditDialog(Map<String, dynamic> item) {
    final dialogFormKey = GlobalKey<FormState>();
    final TextEditingController dialogPortionController = TextEditingController(
      text: item['jumlah_porsi'].toString(),
    );
    final TextEditingController dialogCatatanController = TextEditingController(
      text: item['catatan'] ?? '',
    );

    DateTime dialogSelectedDate = DateTime.parse(item['tanggal']);
    final DateTime originalDate = DateTime.parse(item['tanggal']);
    bool isDialogLoading = false;

    DateTime today = DateHelper.todayWita();
    DateTime limit = originalDate.subtract(const Duration(days: 2));
    final bool isDateLocked = !today.isBefore(limit);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (innerContext, setStateDialog) {
            final String currentDateStr = dialogSelectedDate
                .toLocal()
                .toString()
                .split(' ')[0];
            final bool isDialogDateDuplicate = _requestHistory.any(
              (req) =>
                  req['tanggal'] == currentDateStr && req['id'] != item['id'],
            );

            return AlertDialog(
              title: const Text('Edit Permintaan Porsi'),
              content: Form(
                key: dialogFormKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Field Tanggal
                      InkWell(
                        onTap: isDateLocked
                            ? null
                            : () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: dialogSelectedDate,
                                  firstDate: DateHelper.nowWita().add(
                                    const Duration(days: 2),
                                  ),
                                  lastDate: DateHelper.nowWita().add(
                                    const Duration(days: 30),
                                  ),
                                );
                                if (date != null) {
                                  setStateDialog(
                                    () => dialogSelectedDate = date,
                                  );
                                }
                              },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Tanggal',
                            border: const OutlineInputBorder(),
                            errorText: isDialogDateDuplicate
                                ? 'Permintaan di tanggal ini sudah ada!'
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${dialogSelectedDate.toLocal()}'.split(' ')[0],
                                style: TextStyle(
                                  color: isDateLocked ? Colors.grey : null,
                                ),
                              ),
                              Icon(
                                isDateLocked
                                    ? Icons.lock
                                    : Icons.calendar_today,
                                size: 20,
                                color: isDateLocked ? Colors.grey : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isDateLocked)
                        const Padding(
                          padding: EdgeInsets.only(top: 8.0),
                          child: Text(
                            '*Tanggal tidak bisa diubah (Maks. H-2)',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                            ),
                          ),
                        ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: dialogPortionController,
                        decoration: InputDecoration(
                          labelText: 'Jumlah Porsi',
                          border: const OutlineInputBorder(),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: TextButton(
                              onPressed: () {
                                setStateDialog(() {
                                  dialogPortionController.text = _maxSiswa
                                      .toString();
                                });
                              },
                              child: const Text('Maks'),
                            ),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Harap isi jumlah porsi';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Masukkan angka valid';
                          }
                          if (int.parse(value) > _maxSiswa) {
                            return 'Maks. $_maxSiswa porsi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: dialogCatatanController,
                        decoration: const InputDecoration(
                          labelText: 'Catatan (Opsional)',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isDialogLoading
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isDateLocked
                      ? null
                      : (isDialogLoading || isDialogDateDuplicate)
                      ? null
                      : () async {
                          if (dialogFormKey.currentState!.validate()) {
                            setStateDialog(() => isDialogLoading = true);

                            final Map<String, dynamic> body = {
                              'tanggal': dialogSelectedDate
                                  .toLocal()
                                  .toString()
                                  .split(' ')[0],
                              'jumlah_porsi': dialogPortionController.text,
                              'catatan': dialogCatatanController.text,
                            };

                            try {
                              final success = await _portionService
                                  .updatePortionRequest(item['id'], body);

                              if (!dialogContext.mounted) return;

                              if (success) {
                                Navigator.of(dialogContext).pop();
                                await _fetchPortionRequests();
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Perubahan berhasil disimpan.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            } catch (e) {
                              debugPrint(e.toString());
                            } finally {
                              if (mounted) {
                                setStateDialog(() => isDialogLoading = false);
                              }
                            }
                          }
                        },
                  child: isDialogLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan'),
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
    // ... SISA KODE BUILD (Tidak ada perubahan, sama persis seperti aslinya)
    final bool disableSubmit = _isDateAlreadyRequested || _selectedDate == null;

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
                          'Formulir Permintaan',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),

                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate:
                                  _selectedDate ??
                                  DateHelper.nowWita().add(
                                    const Duration(days: 2),
                                  ),
                              firstDate: DateHelper.nowWita().add(
                                const Duration(days: 2),
                              ),
                              lastDate: DateHelper.nowWita().add(
                                const Duration(days: 30),
                              ),
                            );
                            if (date != null) {
                              setState(() => _selectedDate = date);
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Tanggal',
                              border: const OutlineInputBorder(),
                              errorText: _isDateAlreadyRequested
                                  ? 'Permintaan di tanggal ini sudah dibuat!'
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
                          controller: _portionController,
                          decoration: InputDecoration(
                            labelText: 'Jumlah Porsi',
                            border: const OutlineInputBorder(),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: TextButton(
                                onPressed: () {
                                  _portionController.text = _maxSiswa
                                      .toString();
                                },
                                child: const Text('Maks'),
                              ),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Harap isi jumlah porsi';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Masukkan angka yang valid';
                            }
                            if (int.parse(value) > _maxSiswa) {
                              return 'Melebihi jumlah siswa ($_maxSiswa)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _catatanController,
                          decoration: const InputDecoration(
                            labelText: 'Catatan (Opsional)',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: disableSubmit || _isLoading
                                ? null
                                : _submitNewData,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Kirim Permintaan'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              PaginatedDataTable(
                header: Text(
                  'Riwayat Permintaan',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                columns: const [
                  DataColumn(label: Text('Tanggal')),
                  DataColumn(label: Text('Jumlah Porsi')),
                  DataColumn(label: Text('Aksi')),
                ],
                source: _dataSource,
                rowsPerPage: _rowsPerPage,
                availableRowsPerPage: const [5, 10, 20],
                onRowsPerPageChanged: (value) {
                  if (value != null) {
                    setState(() => _rowsPerPage = value);
                  }
                },
              ),
            ],
          );
  }
}

// Data Source Class (Sama persis)
class _RequestDataSource extends DataTableSource {
  List<Map<String, dynamic>> _data;
  final Function(Map<String, dynamic>) onEdit;
  final BuildContext context;

  _RequestDataSource(this._data, this.onEdit, this.context);

  void updateData(List<Map<String, dynamic>> newData) {
    _data = newData;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;
    final item = _data[index];

    return DataRow(
      cells: [
        DataCell(Text(item['tanggal'] ?? '')),
        DataCell(Text('${item['jumlah_porsi']} Porsi')),
        DataCell(
          IconButton(
            icon: Icon(
              Icons.edit,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () => onEdit(item),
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
}
