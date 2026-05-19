import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:ta_flutter_frontend/data/services/sppg/forecasting_service.dart';

class SppgForecastingScreen extends StatefulWidget {
  const SppgForecastingScreen({super.key});

  @override
  State<SppgForecastingScreen> createState() => _SppgForecastingScreenState();
}

class _SppgForecastingScreenState extends State<SppgForecastingScreen> {
  final SppgForecastingService _service = SppgForecastingService();
  
  bool _isLoading = true;
  String _errorMessage = '';

  // 3 Line Spots
  final List<FlSpot> _historySpots = [];
  final List<FlSpot> _forecast1Spots = []; // Untuk H+1
  final List<FlSpot> _forecast2Spots = []; // Untuk H+2
  
  double _maxX = 0;
  double _maxY = 150;
  
  int _forecast = 0;
  int _bufferConfig = 0;
  int _bufferAmount = 0;

  @override
  void initState() {
    super.initState();
    _loadForecastData();
  }

  Future<void> _loadForecastData() async {
    try {
      final data = await _service.fetchForecastingData();
      _processChartData(data);
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _processChartData(Map<String, dynamic> data) {
    final summary = data['summary'] ?? {};
    final List<dynamic> rawAttendances = summary['total_attendances_per_day'] ?? [];
    
    // Urutkan data berdasarkan tanggal secara ascending (dari terlama ke terbaru)
    rawAttendances.sort((a, b) => a['tanggal'].compareTo(b['tanggal']));

    _historySpots.clear();
    _forecast1Spots.clear();
    _forecast2Spots.clear();

    double tempMaxX = 0;
    double tempMaxY = 0;

    // 1. Mapping Data Historis (H- sampai H)
    for (int i = 0; i < rawAttendances.length; i++) {
      final double yVal = (rawAttendances[i]['total_hadir'] as num).toDouble();
      
      _historySpots.add(FlSpot(i.toDouble(), yVal));

      if (yVal > tempMaxY) tempMaxY = yVal;
      tempMaxX = i.toDouble();
    }

    // 2 & 3. Mapping Data Prediksi (H+1 dan H+2)
    if (_historySpots.isNotEmpty) {
      final lastHistorySpot = _historySpots.last;

      final double firstForecast = (summary['total_first_forecast'] as num?)?.toDouble() ?? 0;
      final double secondForecast = (summary['total_second_forecast'] as num?)?.toDouble() ?? 0;

      // Hitung ringkasan rata-rata
      _bufferConfig = (data['config']?['buffer'] as num?)?.toInt() ?? 0;
      _bufferAmount = (firstForecast.round() * (_bufferConfig/100)).round();
      _forecast = firstForecast.round();

      // Buat Spot untuk H+1 dan H+2
      final spotH1 = FlSpot(tempMaxX + 1, firstForecast);
      final spotH2 = FlSpot(tempMaxX + 2, secondForecast);

      // Line 2: Sambungan dari H ke H+1
      _forecast1Spots.add(lastHistorySpot);
      _forecast1Spots.add(spotH1);

      // Line 3: Sambungan dari H+1 ke H+2
      _forecast2Spots.add(spotH1);
      _forecast2Spots.add(spotH2);

      if (firstForecast > tempMaxY) tempMaxY = firstForecast;
      if (secondForecast > tempMaxY) tempMaxY = secondForecast;
      tempMaxX += 2;
    }

    // Set batas chart (+30 agar garis tidak mentok atap grafik)
    _maxX = tempMaxX;
    _maxY = tempMaxY + 30;
  }

  // Widget custom untuk label di sumbu X bagian bawah (Format H, H+1, H-1)
  Widget _bottomTitleWidgets(double value, TitleMeta meta) {
    final int index = value.toInt();
    
    // Validasi agar tidak merender label di luar batas data
    if (value < 0 || index > _maxX || value % 1 != 0 || _historySpots.isEmpty) {
      return const SizedBox.shrink();
    }

    // Tentukan titik "H" (Data aktual/historis terakhir)
    final int lastHistoryIndex = _historySpots.length - 1;
    final int diff = index - lastHistoryIndex;

    String labelText;
    Color labelColor = Colors.grey.shade700;

    if (diff == 0) {
      labelText = 'H';
    } else if (diff < 0) {
      labelText = 'H$diff'; // Menghasilkan string seperti H-1, H-2
    } else {
      labelText = 'H+$diff'; // Menghasilkan string seperti H+1, H+2
      // Warnai label prediksi sesuai garisnya
      if (diff == 1) labelColor = Colors.orange;
      if (diff == 2) labelColor = Colors.deepOrange; 
    }

    final style = TextStyle(
      fontWeight: FontWeight.bold, 
      fontSize: 12,
      color: labelColor,
    );

    return SideTitleWidget(
      meta: meta,
      space: 8,
      child: Text(labelText, style: style),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(_errorMessage, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadForecastData, child: const Text('Coba Lagi')),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grafik Prediksi Total',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: true),
                          titlesData: FlTitlesData(
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: _bottomTitleWidgets,
                                reservedSize: 30,
                                interval: 1,
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: true),
                          minX: 0,
                          maxX: _maxX,
                          minY: 0,
                          maxY: _maxY,
                          lineBarsData: [
                            LineChartBarData(
                              spots: _forecast2Spots,
                              isCurved: false,
                              color: Colors.deepOrange,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dashArray: [5, 5], 
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.deepOrange.withValues(alpha: 0.3),
                              ),
                            ),
                            LineChartBarData(
                              spots: _forecast1Spots,
                              isCurved: true,
                              color: Colors.orange,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dashArray: [5, 5], 
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.orange.withValues(alpha: 0.3),
                              ),
                            ),
                            LineChartBarData(
                              spots: _historySpots,
                              isCurved: true,
                              color: Theme.of(context).colorScheme.primary,
                              barWidth: 4,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Ringkasan', style: Theme.of(context).textTheme.titleLarge),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Prediksi (H+1): ', textAlign: TextAlign.start),
                            Text('$_forecast porsi', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Buffer / Cadangan: ', textAlign: TextAlign.start),
                            Text('$_bufferConfig% ($_bufferAmount)', style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.question_mark, color: Colors.orange.shade800),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Grafik ini menunjukkan peramalan total berdasarkan data historis kehadiran siswa dari semua sekolah.',
                      style: TextStyle(
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}