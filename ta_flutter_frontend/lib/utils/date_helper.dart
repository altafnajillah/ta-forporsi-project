import 'package:intl/intl.dart';

class DateHelper {
  /// Format: Kamis, 30 April 2026
  static String formatTerbilang(String tanggal) {
    try {
      DateTime dateTime = DateTime.parse(tanggal);
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(dateTime);
    } catch (e) {
      return "Format Tanggal Salah";
    }
  }

  /// Format opsional: 30-04-2026
  static String formatSingkat(String tanggal) {
    try {
      DateTime dateTime = DateTime.parse(tanggal);
      return DateFormat('dd-MM-yyyy').format(dateTime);
    } catch (e) {
      return "-";
    }
  }

  /// Mendapatkan waktu saat ini berdasarkan zona waktu WITA (Asia/Makassar, UTC+8)
  static DateTime nowWita() {
    DateTime utcTime = DateTime.now().toUtc();
    DateTime witaTime = utcTime.add(const Duration(hours: 8));
    // Kita kembalikan sebagai local DateTime agar tidak ada offset aneh saat diparsing oleh DatePicker
    // Namun jam dan tanggalnya murni WITA.
    return DateTime(
      witaTime.year,
      witaTime.month,
      witaTime.day,
      witaTime.hour,
      witaTime.minute,
      witaTime.second,
    );
  }

  /// Mendapatkan tanggal hari ini (jam 00:00:00) berdasarkan zona waktu WITA
  static DateTime todayWita() {
    DateTime wita = nowWita();
    return DateTime(wita.year, wita.month, wita.day);
  }
}