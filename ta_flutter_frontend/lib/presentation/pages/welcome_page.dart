import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:ta_flutter_frontend/utils/date_helper.dart';
import 'dart:convert';
import '../../core/config/app_config.dart';
import 'login_page.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  DateTime _selectedDate = DateHelper.nowWita();
  String? _selectedSppg;
  List<dynamic> _sppgs = [];
  List<dynamic> _menus = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchSppgs();
    _fetchMenus();
  }

  Future<void> _fetchSppgs() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/public-sppgs'),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _sppgs = data['data'];
        });
      }
    } catch (e) {
      debugPrint('Error fetching SPPGs: $e');
    }
  }

  Future<void> _fetchMenus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
      String url = '${AppConfig.baseUrl}/public-menus?tanggal=$formattedDate';
      if (_selectedSppg != null) {
        url += '&sppg_id=$_selectedSppg';
      }

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _menus = data['data'];
        });
      }
    } catch (e) {
      debugPrint('Error fetching menus: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _fetchMenus();
    }
  }

  void _showMenuDetail(dynamic menu) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(menu['nama_menu']),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Penyedia: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: '${menu['sppg']['nama_sppg']}'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Tanggal Saji: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(
                        text:
                            DateHelper.formatTerbilang(menu['tanggal_saji']),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                        text: 'Harga: ',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: 'Rp ${menu['harga']}'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                const Text(
                  'Gizi:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                if (menu['gizi'] != null && menu['gizi'].toString().isNotEmpty)
                  ...menu['gizi']
                      .toString()
                      .split(';')
                      .where((item) => item.trim().isNotEmpty)
                      .map((item) {
                        final parts = item.split(':');

                        if (parts.length >= 2) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: 4.0,
                              left: 8.0,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '• ${parts[0].trim()}: ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    parts.sublist(1).join(':').trim(),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: 4.0,
                            left: 8.0,
                          ),
                          child: Text('• ${item.trim()}'),
                        );
                      })
                else
                  const Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Text('-'),
                  ),

                const SizedBox(height: 8),
                const Text(
                  'Deskripsi:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(menu['deskripsi'] ?? '-'),
              ],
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
  }

  @override
  Widget build(BuildContext context) {
    String displayDate = DateHelper.formatSingkat(_selectedDate.toString());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Hari Ini'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.login),
            label: const Text('Login'),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: InkWell(
                    onTap: () => _selectDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(displayDate),
                          const Icon(Icons.calendar_today, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // --- PERUBAHAN DI SINI: Menggunakan DropdownMenu ---
                Expanded(
                  flex: 2,
                  child: DropdownMenu<String?>(
                    expandedInsets: EdgeInsets.zero, // Membuatnya mengisi lebar container
                    enableFilter: true, // Fitur ini memungkinkan pencarian dengan mengetik
                    enableSearch: true,
                    label: const Text('Filter SPPG'),
                    hintText: 'Cari SPPG...',
                    inputDecorationTheme: const InputDecorationTheme(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    initialSelection: _selectedSppg,
                    onSelected: (String? val) {
                      setState(() {
                        _selectedSppg = val;
                      });
                      _fetchMenus();
                    },
                    dropdownMenuEntries: [
                      const DropdownMenuEntry<String?>(
                        value: null,
                        label: 'Semua SPPG',
                      ),
                      ..._sppgs.map((sppg) {
                        return DropdownMenuEntry<String?>(
                          value: sppg['id'].toString(),
                          label: sppg['nama_sppg'].toString(),
                        );
                      }),
                    ],
                  ),
                ),
                // --- AKHIR PERUBAHAN ---
                
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _menus.isEmpty
                ? const Center(child: Text('Tidak ada menu untuk tanggal ini.'))
                : ListView.builder(
                    itemCount: _menus.length,
                    itemBuilder: (context, index) {
                      final menu = _menus[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: ListTile(
                          title: Text(
                            menu['nama_menu'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${menu['sppg']['nama_sppg']} - Rp ${menu['harga']}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showMenuDetail(menu),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}