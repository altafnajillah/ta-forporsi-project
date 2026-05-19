import 'package:flutter/material.dart';
import 'package:ta_flutter_frontend/data/services/admin/user_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/config/app_config.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final UserService _service = UserService();

  List<dynamic> _usersData = [];
  List<dynamic> _sppgList = [];
  bool _isLoading = true;
  String _searchQuery = '';

  int? _sortColumnIndex;
  bool _isAscending = true;
  int _rowsPerPage = 10;

  @override
  void initState() {
    super.initState();
    _loadData();
    _fetchSppgList();
  }

  Future<void> _fetchSppgList() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/public-sppgs'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sppgList = data['data'];
        });
      }
    } catch (e) {
      debugPrint('Error fetching SPPGs: $e');
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _service.fetchUsers();
      setState(() {
        _usersData = data;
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

  List<dynamic> get _filteredUsers {
    List<dynamic> filtered = _usersData.where((user) {
      final searchLower = _searchQuery.toLowerCase();
      final nama = user['name']?.toString().toLowerCase() ?? '';
      final email = user['email']?.toString().toLowerCase() ?? '';
      return nama.contains(searchLower) || email.contains(searchLower);
    }).toList();

    if (_sortColumnIndex != null) {
      filtered.sort((a, b) {
        String columnKey = 'role';
        String valA = a[columnKey]?.toString() ?? '';
        String valB = b[columnKey]?.toString() ?? '';
        int cmp = valA.compareTo(valB);
        return _isAscending ? cmp : -cmp;
      });
    }

    return filtered;
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _isAscending = ascending;
    });
  }

  // Fungsi untuk Menampilkan Dialog Tambah/Edit
  void _showUserDialog({Map<String, dynamic>? user}) {
    final isEdit = user != null;
    final nameController = TextEditingController(
      text: isEdit ? user['name'] : '',
    );
    final emailController = TextEditingController(
      text: isEdit ? user['email'] : '',
    );

    // Password kosong saat edit agar tidak terubah jika tidak diisi
    final passwordController = TextEditingController();

    // Default nilai role menyesuaikan JSON
    String selectedRole = isEdit ? user['role'] : 'admin_sekolah';

    // Controllers untuk Sekolah
    final schoolNamaController = TextEditingController(
      text: isEdit && user['school'] != null
          ? user['school']['nama_sekolah']
          : '',
    );
    final schoolAlamatController = TextEditingController(
      text: isEdit && user['school'] != null ? user['school']['alamat'] : '',
    );
    final schoolJumlahSiswaController = TextEditingController(
      text: isEdit && user['school'] != null
          ? user['school']['jumlah_siswa_total']?.toString()
          : '',
    );
    String? selectedSppgId = isEdit && user['school'] != null
        ? user['school']['sppg_id']?.toString()
        : null;

    // Controllers untuk SPPG
    final sppgNamaController = TextEditingController(
      text: isEdit && user['sppg'] != null ? user['sppg']['nama_sppg'] : '',
    );
    final sppgAlamatController = TextEditingController(
      text: isEdit && user['sppg'] != null ? user['sppg']['alamat'] : '',
    );
    final sppgNoTelpController = TextEditingController(
      text: isEdit && user['sppg'] != null ? user['sppg']['no_telp'] : '',
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool isSubmitting = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> handleSubmit() async {
              setDialogState(() => isSubmitting = true);

              final Map<String, dynamic> payload = {
                'name': nameController.text,
                'email': emailController.text,
                'role': selectedRole,
              };

              // Tambahkan password ke payload jika diisi
              if (passwordController.text.isNotEmpty) {
                payload['password'] = passwordController.text;
              }

              if (selectedRole == 'admin_sekolah') {
                payload['school'] = {
                  'nama_sekolah': schoolNamaController.text,
                  'alamat': schoolAlamatController.text,
                  'jumlah_siswa_total':
                      int.tryParse(schoolJumlahSiswaController.text) ?? 0,
                  'sppg_id': selectedSppgId,
                };
              } else if (selectedRole == 'admin_sppg') {
                payload['sppg'] = {
                  'nama_sppg': sppgNamaController.text,
                  'alamat': sppgAlamatController.text,
                  'no_telp': sppgNoTelpController.text,
                };
              }

              bool success;
              if (isEdit) {
                success = await _service.updateUser(user['id'], payload);
              } else {
                success = await _service.createUser(payload);
              }

              if (!context.mounted) return;

              if (success) {
                Navigator.pop(context); // Tutup dialog
                _loadData(); // Refresh tabel
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isEdit ? 'Berhasil diperbarui' : 'Berhasil ditambahkan',
                    ),
                  ),
                );
              } else {
                setDialogState(() => isSubmitting = false);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Proses gagal')));
              }
            }

            return AlertDialog(
              title: Text(isEdit ? 'Edit Pengguna' : 'Tambah Pengguna'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nama'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: isEdit
                            ? 'Password (Kosongkan jika tidak diubah)'
                            : 'Password',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: const [
                        DropdownMenuItem(
                          value: 'admin_pemerintah',
                          child: Text('Admin'),
                        ),
                        DropdownMenuItem(
                          value: 'admin_sekolah',
                          child: Text('Sekolah'),
                        ),
                        DropdownMenuItem(
                          value: 'admin_sppg',
                          child: Text('SPPG'),
                        ),
                      ],
                      onChanged: isEdit
                          ? null
                          : (val) => setDialogState(() => selectedRole = val!),
                    ),

                    if (selectedRole == 'admin_sekolah') ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: schoolNamaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Sekolah',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: schoolAlamatController,
                        decoration: const InputDecoration(
                          labelText: 'Alamat Sekolah',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: schoolJumlahSiswaController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah Siswa Total',
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedSppgId,
                        decoration: const InputDecoration(
                          labelText: 'SPPG Terkait',
                        ),
                        items: _sppgList.map((sppg) {
                          return DropdownMenuItem<String>(
                            value: sppg['id'].toString(),
                            child: Text(sppg['nama_sppg']),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setDialogState(() => selectedSppgId = val),
                      ),
                    ],

                    if (selectedRole == 'admin_sppg') ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: sppgNamaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama SPPG',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: sppgAlamatController,
                        decoration: const InputDecoration(
                          labelText: 'Alamat SPPG',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: sppgNoTelpController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'No. Telepon SPPG',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : handleSubmit,
                  child: isSubmitting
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
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final users = _filteredUsers;

    final DataTableSource source = _UserDataTableSource(
      data: users,
      context: context,
      onEdit: (user) => _showUserDialog(user: Map<String, dynamic>.from(user)),
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manajemen Pengguna',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari Pengguna',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _showUserDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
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
                  sortColumnIndex: _sortColumnIndex,
                  sortAscending: _isAscending,
                  rowsPerPage: _rowsPerPage,
                  availableRowsPerPage: const [5, 10, 20],
                  onRowsPerPageChanged: (value) =>
                      setState(() => _rowsPerPage = value ?? 5),
                  columnSpacing: 20,
                  horizontalMargin: 20,
                  showCheckboxColumn: false,
                  columns: [
                    const DataColumn(label: Text('Nama')),
                    const DataColumn(label: Text('Email')),
                    DataColumn(
                      label: const Text('Role'),
                      onSort: (columnIndex, ascending) =>
                          _onSort(columnIndex, ascending),
                    ),
                    const DataColumn(label: Text('Aksi')),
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

class _UserDataTableSource extends DataTableSource {
  final List<dynamic> data;
  final BuildContext context;
  final Function(Map<String, dynamic>) onEdit;

  _UserDataTableSource({
    required this.data,
    required this.context,
    required this.onEdit,
  });

  // Helper untuk memformat role menjadi lebih rapi
  String _formatRole(String role) {
    switch (role) {
      case 'admin_pemerintah':
        return 'Admin';
      case 'admin_sekolah':
        return 'Sekolah';
      case 'admin_sppg':
        return 'SPPG';
      default:
        return role;
    }
  }

  @override
  DataRow? getRow(int index) {
    if (index >= data.length) return null;
    final user = data[index];

    return DataRow(
      cells: [
        DataCell(Text(user['name']?.toString() ?? '-')),
        DataCell(Text(user['email']?.toString() ?? '-')),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(_formatRole(user['role']?.toString() ?? '-')),
          ),
        ),
        DataCell(
          IconButton(
            icon: Icon(
              Icons.edit,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () => onEdit(user),
            tooltip: 'Edit Pengguna',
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
