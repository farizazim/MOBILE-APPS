import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import "package:fl_chart/fl_chart.dart";
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class IotMonitorPage extends StatefulWidget {
  const IotMonitorPage({super.key});

  @override
  State<IotMonitorPage> createState() => _IotMonitorPageState();
}

class _IotMonitorPageState extends State<IotMonitorPage> {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseReference _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: "https://jm26ass3-default-rtdb.asia-southeast1.firebasedatabase.app",
  ).ref();

  String temperatureValue = '--';
  String humidityValue    = '--';
  String airQuality       = '--';
  String irValue          = 'false';

  // History lists for charts (max 20 points each)
  final List<double> _tempHistory = [];
  final List<double> _humHistory  = [];
  final List<double> _gasHistory  = [];
  static const int _maxPoints = 20;

  void _addPoint(List<double> list, double value) {
    list.add(value);
    if (list.length > _maxPoints) list.removeAt(0);
  }

  void _readSensor() {
    _database.child('sensors').onValue.listen((event) async {
      final data = event.snapshot.value;

      if (data == null || data is! Map) return;

      final temp = double.tryParse(data['temperature'].toString());
      final hum = double.tryParse(data['humidity'].toString());
      final gas = double.tryParse(data['gasPPM'].toString());
      final ir = data['irDetected'] == true ||
          data['irDetected'].toString() == 'true';

      setState(() {
        temperatureValue = data['temperature'].toString();
        humidityValue = data['humidity'].toString();
        airQuality = data['gasPPM'].toString();
        irValue = ir.toString();

        if (temp != null) _addPoint(_tempHistory, temp);
        if (hum != null) _addPoint(_humHistory, hum);
        if (gas != null) _addPoint(_gasHistory, gas);
      });

      // ✅ Save ONLY valid full snapshot (no fake 0 values)
      if (temp != null && hum != null && gas != null) {
        await _firestore.collection('sensor_logs').add({
          'temperature': temp,
          'humidity': hum,
          'gasPPM': gas,
          'irDetected': ir,
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _readSensor();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0FA),
      appBar: AppBar(
        title: const Text(
          'Sensor Monitor',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A00A8),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Section label
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'SENSOR READING',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF7A6FA0),
                    letterSpacing: 0.8,
                  ),
                ),
              ),


              // ── Top row: Temperature + Humidity ──────────────────
              Row(
                children: [
                  Expanded(
                    child: _SensorCard(
                      icon: Icons.thermostat_rounded,
                      iconColor: const Color(0xFFFF6B6B),
                      iconBg: const Color(0xFFFFEEEE),
                      label: 'Temperature',
                      value: temperatureValue,
                      unit: '°C',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _SensorCard(
                      icon: Icons.water_drop_rounded,
                      iconColor: const Color(0xFF4DA8DA),
                      iconBg: const Color(0xFFE8F4FD),
                      label: 'Humidity',
                      value: humidityValue,
                      unit: '%',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ── Bottom row: Gas + IR ──────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: _SensorCard(
                      icon: Icons.air_rounded,
                      iconColor: const Color(0xFF6BCB77),
                      iconBg: const Color(0xFFEEFBF0),
                      label: 'Air Quality',
                      value: airQuality,
                      unit: 'ppm',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: _IRCard(irValue: irValue)),
                ],
              ),

              const SizedBox(height: 15),

              // Section label
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 12),
                child: Text(
                  'CHART SENSOR',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF7A6FA0),
                    letterSpacing: 0.8,
                  ),
                ),
              ),

              // ── Charts ──────────────────────────────────────────
              _ChartCard(
                label: 'Temperature',
                unit: '°C',
                color: const Color(0xFFFF6B6B),
                data: _tempHistory,
              ),

              const SizedBox(height: 14),

              _ChartCard(
                label: 'Humidity',
                unit: '%',
                color: const Color(0xFF4DA8DA),
                data: _humHistory,
              ),

              const SizedBox(height: 14),

              _ChartCard(
                label: 'Air Quality',
                unit: 'ppm',
                color: const Color(0xFF6BCB77),
                data: _gasHistory,
              ),

              const SizedBox(height: 20),

            ],
          ),
        ),
      ),
    );
  }
}

// ── Line chart card ───────────────────────────────────────────
class _ChartCard extends StatelessWidget {
  final String label;
  final String unit;
  final Color color;
  final List<double> data;

  const _ChartCard({
    required this.label,
    required this.unit,
    required this.color,
    required this.data,
  });

  List<FlSpot> get _spots => data.isEmpty
      ? []
      : data
      .asMap()
      .entries
      .map((e) => FlSpot(e.key.toDouble(), e.value))
      .toList();

  double get _minY {
    if (data.isEmpty) return 0;
    final min = data.reduce((a, b) => a < b ? a : b);
    return (min - (min * 0.05)).floorToDouble();
  }

  double get _maxY {
    if (data.isEmpty) return 100;
    final max = data.reduce((a, b) => a > b ? a : b);
    return (max + (max * 0.05)).ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4A00A8).withOpacity(0.08),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Card header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Chart or empty state
          SizedBox(
            height: 120,
            child: data.isEmpty
                ? Center(
              child: Text(
                'Waiting for data…',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade400,
                ),
              ),
            )
                : LineChart(
              LineChartData(
                minY: _minY,
                maxY: _maxY,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: ((_maxY - _minY) / 3)
                      .clamp(1, double.infinity),
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: const Color(0xFF4A00A8).withOpacity(0.07),
                    strokeWidth: 0.8,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: ((_maxY - _minY) / 3)
                          .clamp(1, double.infinity),
                      getTitlesWidget: (val, _) => Text(
                        val.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF7A6FA0),
                        ),
                      ),
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (spots) => spots
                        .map((s) => LineTooltipItem(
                      '${s.y.toStringAsFixed(1)} $unit',
                      TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ))
                        .toList(),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: _spots,
                    isCurved: true,
                    color: color,
                    barWidth: 2,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, _, __, index) =>
                          FlDotCirclePainter(
                            radius: index == data.length - 1 ? 4 : 0,
                            color: color,
                            strokeWidth: 0,
                          ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          color.withOpacity(0.18),
                          color.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Point count label
          if (data.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${data.length} of 20 readings',
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF7A6FA0),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Reusable sensor card ──────────────────────────────────────
class _SensorCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String unit;

  const _SensorCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4A00A8).withOpacity(0.08),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF7A6FA0),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const SizedBox(width: 3),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  unit,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF7A6FA0),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── IR status card ────────────────────────────────────────────
class _IRCard extends StatelessWidget {
  final String irValue;

  const _IRCard({required this.irValue});

  @override
  Widget build(BuildContext context) {
    final bool detected = irValue == 'true';
    final Color statusColor =
    detected ? const Color(0xFFFF6B6B) : const Color(0xFF6BCB77);
    final Color statusBg =
    detected ? const Color(0xFFFFEEEE) : const Color(0xFFEEFBF0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4A00A8).withOpacity(0.08),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.sensors_rounded, size: 22),
          ),
          const SizedBox(height: 14),
          const Text(
            'IR Sensor',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF7A6FA0),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detected ? 'Detected' : 'Clear',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),

        ],
      ),
    );
  }
}