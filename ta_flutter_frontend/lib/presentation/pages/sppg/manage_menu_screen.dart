import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/sppg/menu_service.dart';
import 'package:ta_flutter_frontend/utils/date_helper.dart';
class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key});

  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Instansiasi Service
  final MenuService _menuService = MenuService();
  
  DateTime? _selectedDate;
  String _menuName = '';
  String _description = '';
  String _nutrition = '';
  int _price = 0;

  int _rowsPerPage = 5;
  bool _isLoading = false;

  List<Map<String, dynamic>> _menuHistory = [];
  late _MenuDataSource _dataSource;

  @override
  void initState() {
    super.initState();
    _dataSource = _MenuDataSource([], context, _editData);
    _fetchData();
  }

  bool _isDateAlreadyExists() {
    if (_selectedDate == null) return false;
    final String formattedDate = _selectedDate!.toLocal().toString().split(' ')[0];
    // Sesuai dengan field "tanggal_saji" dari API
    return _menuHistory.any((item) => item['tanggal_saji'] == formattedDate);
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _menuService.fetchMenus();
      if (mounted) {
        setState(() {
          _menuHistory = data;
          _dataSource.updateData(_menuHistory);
        });
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      if (_selectedDate == null) _showError('Harap pilih tanggal saji terlebih dahulu.');
      return;
    }

    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    try {
      final String formattedDate = _selectedDate!.toLocal().toString().split(' ')[0];
      
      final success = await _menuService.createMenu(
        _menuName, _description, formattedDate, _nutrition, _price
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Menu "$_menuName" berhasil dicatat.')),
        );
        _formKey.currentState?.reset();
        setState(() => _selectedDate = null);

        await _fetchData(); 
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _editData(int id, String newMenu, String newDesc, String newDate, String newNutrition, int newPrice) async {
    setState(() => _isLoading = true);

    try {
      final success = await _menuService.updateMenu(
        id, newMenu, newDesc, newDate, newNutrition, newPrice
      );

      if (success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data menu harian berhasil diperbarui.')),
        );
        await _fetchData();
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    final cleanMessage = message.replaceAll('Exception: ', '');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(cleanMessage), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                        Text('Data Menu Harian', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        
                        TextFormField(
                          decoration: const InputDecoration(labelText: 'Nama Menu', border: OutlineInputBorder()),
                          validator: (value) => value == null || value.isEmpty ? 'Harap isi nama menu' : null,
                          onSaved: (value) => _menuName = value!,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()),
                          maxLines: 2,
                          validator: (value) => value == null || value.isEmpty ? 'Harap isi deskripsi menu' : null,
                          onSaved: (value) => _description = value!,
                        ),
                        const SizedBox(height: 16),

                        InkWell(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateHelper.nowWita(),
                              firstDate: DateHelper.nowWita().subtract(const Duration(days: 30)),
                              lastDate: DateHelper.nowWita().add(const Duration(days: 30)),
                            );
                            if (date != null) setState(() => _selectedDate = date);
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Tanggal Saji', border: OutlineInputBorder()),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_selectedDate == null ? 'Pilih Tanggal Saji' : '${_selectedDate!.toLocal()}'.split(' ')[0]),
                                const Icon(Icons.calendar_today, size: 20),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          decoration: const InputDecoration(
                            labelText: 'Gizi',
                            border: OutlineInputBorder(),
                            helperText: 'Pisahkan setiap unsur gizi dengan titik koma (;)',
                            helperStyle: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                          ),
                          validator: (value) => value == null || value.isEmpty ? 'Harap isi kandungan gizi' : null,
                          onSaved: (value) => _nutrition = value!,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          decoration: const InputDecoration(labelText: 'Harga (Rp)', border: OutlineInputBorder()),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Harap isi harga menu';
                            if (int.tryParse(value) == null) return 'Masukkan angka valid';
                            return null;
                          },
                          onSaved: (value) => _price = int.parse(value!),
                        ),
                        const SizedBox(height: 24),
                        
                        if (_isDateAlreadyExists())
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              'Menu untuk tanggal saji ini sudah terdaftar.',
                              style: TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ),
                        
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isDateAlreadyExists() ? null : _saveData,
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                            child: const Text('Kirim Menu'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              PaginatedDataTable(
                header: const Text('Riwayat Saji'),
                columns: const [
                  DataColumn(label: Text('Tanggal Saji')),
                  DataColumn(label: Text('Nama Menu')),
                  DataColumn(label: Text('Harga')),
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

// Data Source Class dengan Penyesuaian Key dari API
class _MenuDataSource extends DataTableSource {
  List<Map<String, dynamic>> _data;
  final BuildContext context;
  final Function(int id, String newMenu, String newDesc, String newDate, String newNutrition, int newPrice) onEditData;

  _MenuDataSource(this._data, this.context, this.onEditData);

  void updateData(List<Map<String, dynamic>> newData) {
    _data = newData;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    if (index >= _data.length) return null;
    final item = _data[index];

    // Parsing harga karena format JSON dari Laravel adalah string decimal ("10000.00")
    int displayPrice = 0;
    if (item['harga'] != null) {
      displayPrice = double.tryParse(item['harga'].toString())?.toInt() ?? 0;
    }

    return DataRow(
      cells: [
        DataCell(Text(item['tanggal_saji'])),
        DataCell(Text(item['nama_menu'] ?? '-')),
        DataCell(Text('Rp $displayPrice')),
        DataCell(
          IconButton(
            onPressed: () => _showEditDialog(item, displayPrice),
            icon: Icon(
              Icons.edit,
              color: Theme.of(context).colorScheme.primary,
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

  void _showEditDialog(Map<String, dynamic> item, int currentPrice) {
    final formKey = GlobalKey<FormState>();
    final DateTime itemDate = DateTime.parse(item['tanggal_saji']);
    // final DateTime now = DateHelper.nowWita();
    final DateTime today = DateHelper.todayWita();
    final bool isPast = itemDate.isBefore(today);

    DateTime selectedDate = DateTime.parse(item['tanggal_saji']);
    String editedMenu = item['nama_menu'] ?? '';
    String editedDesc = item['deskripsi'] ?? '';
    String editedNutrition = item['gizi'] ?? '';
    int editedPrice = currentPrice;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Edit Menu Harian'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Saji',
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
                            const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: editedMenu,
                        decoration: const InputDecoration(labelText: 'Nama Menu', border: OutlineInputBorder()),
                        validator: (value) => value == null || value.isEmpty ? 'Harap isi nama menu' : null,
                        onSaved: (value) => editedMenu = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: editedDesc,
                        decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder()),
                        maxLines: 2,
                        validator: (value) => value == null || value.isEmpty ? 'Harap isi deskripsi' : null,
                        onSaved: (value) => editedDesc = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: editedNutrition,
                        decoration: const InputDecoration(
                          labelText: 'Kandungan Gizi', 
                          border: OutlineInputBorder(),
                          helperText: 'Pisahkan dengan titik koma (;)',
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Harap isi kandungan gizi' : null,
                        onSaved: (value) => editedNutrition = value!,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: editedPrice.toString(),
                        decoration: const InputDecoration(labelText: 'Harga (Rp)', border: OutlineInputBorder()),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Harap isi harga';
                          if (int.tryParse(value) == null) return 'Masukkan angka valid';
                          return null;
                        },
                        onSaved: (value) => editedPrice = int.parse(value!),
                      ),
                      const SizedBox(height: 16),
                      if (isPast) 
                        const Text('Tidak dapat mengedit menu yang sudah lewat', style: TextStyle(color: Colors.red))
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                ElevatedButton(
                  onPressed: isPast ? null :  () {
                    if (formKey.currentState!.validate()) {
                      formKey.currentState!.save();
                      Navigator.pop(context); 
                      final String newDate = selectedDate.toLocal().toString().split(' ')[0];
                      onEditData(item['id'], editedMenu, editedDesc, newDate, editedNutrition, editedPrice);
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