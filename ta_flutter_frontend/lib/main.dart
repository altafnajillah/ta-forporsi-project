import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'presentation/pages/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistem Manajemen Porsi Gizi',
      themeMode: ThemeMode.system, // bisa diganti manual nanti
      theme: lightTheme,
      // darkTheme: darkTheme, // Uncomment jika darkTheme sudah dibuat
      home: const SplashPage(),
    );
  }

  final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    
    // Mengatur default font ke Open Sans
    fontFamily: 'Open Sans', 

    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF1D54F3), // Biru Utama logo dan tombol
      onPrimary: Colors.white,
      secondary: Color(0xFFE2EAFB), // Latar menu aktif
      onSecondary: Color(0xFF1E293B),
      error: Color(0xFFDC2626), // Merah untuk tombol keluar/error
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF1E293B), // Warna teks utama
    ),

    scaffoldBackgroundColor: const Color(0xFFF8FAFC), // Warna latar belakang abu-abu sangat muda

    // Tema App Header (AppBar)
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white, // Menyesuaikan dengan UI yang dominan putih
      foregroundColor: Color(0xFF1E293B), // Warna ikon dan teks default
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Open Sans',
        color: Color(0xFF1E293B),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(
        color: Color(0xFF1E293B),
      ),
    ),

    cardColor: Colors.white,
    dividerColor: const Color(0xFFE2E8F0),

    // Tema Text (TextTheme)
    textTheme: const TextTheme(
      // Teks utama untuk judul atau heading
      titleLarge: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold),
      titleMedium: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w600),
      
      // Teks reguler
      bodyLarge: TextStyle(color: Color(0xFF1E293B)), 
      
      // Teks sekunder (abu-abu) untuk deskripsi atau label chart
      bodyMedium: TextStyle(color: Color(0xFF64748B)), 
    ),

    // Tema Button (ElevatedButton)
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1D54F3), // Biru utama
        foregroundColor: Colors.white, // Teks putih
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: const TextStyle(
          fontFamily: 'Open Sans',
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),

    // Tema DrawerItem / Sidebar Menu (ListTile)
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      selectedColor: const Color(0xFF1D54F3), // Warna teks & icon saat aktif
      selectedTileColor: const Color(0xFFE2EAFB), // Latar biru muda saat aktif
      iconColor: const Color(0xFF475569), // Warna icon default
      textColor: const Color(0xFF475569), // Warna teks default
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),

    // Tema Form / Input (InputDecoration)
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
      labelStyle: const TextStyle(color: Color(0xFF64748B)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF1D54F3), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
    ),

    // Tema Tabel (DataTable)
    dataTableTheme: const DataTableThemeData(
      headingRowColor: WidgetStatePropertyAll(Color(0xFFF8FAFC)), // Latar header tabel
      headingTextStyle: TextStyle(
        fontFamily: 'Open Sans',
        color: Color(0xFF1E293B),
        fontWeight: FontWeight.bold,
      ),
      dataTextStyle: TextStyle(
        fontFamily: 'Open Sans',
        color: Color(0xFF64748B), // Warna data tabel keabu-abuan
      ),
      dividerThickness: 1,
      horizontalMargin: 16,
      columnSpacing: 24,
    ),
  );
}