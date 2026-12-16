// Lab 6 Task 1 + 2 - Sensor Lab
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../data/calibration_store.dart';

// Lab 6 Task 1 + Task 2 (calibration)
class SensorLabScreen extends StatefulWidget {
  const SensorLabScreen({super.key});

  @override
  State<SensorLabScreen> createState() => _SensorLabScreenState();
}

class _SensorLabScreenState extends State<SensorLabScreen> {
  List<double> offsets = [0, 0, 0];
  late final Stream<AccelerometerEvent> _accStream;
  bool _calibrating = false;

  @override
  void initState() {
    super.initState();
    _accStream = accelerometerEventStream(); // created once
    _loadOffsets();
  }

  Future<void> _loadOffsets() async {
    final saved = await CalibrationStore.load();
    setState(() => offsets = saved);
  }

  // Task 2.3 - average 50 samples, Z should be 9.81 when flat
  Future<void> _calibrate() async {
    setState(() => _calibrating = true);
    try {
      final samples = await accelerometerEventStream()
          .take(50)
          .toList()
          .timeout(const Duration(seconds: 5)); // Task 2.5
      double x = 0, y = 0, z = 0;
      for (final e in samples) {
        x += e.x;
        y += e.y;
        z += e.z;
      }
      final newOffsets = [x / 50 - 0, y / 50 - 0, z / 50 - 9.81];
      await CalibrationStore.save(newOffsets);
      setState(() => offsets = newOffsets);
    } on TimeoutException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No sensor data. Try again.')));
      }
    }
    setState(() => _calibrating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sensor Lab')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Accelerometer', style: TextStyle(fontWeight: FontWeight.bold)),
            StreamBuilder<AccelerometerEvent>(
              stream: _accStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for accelerometer data...');
                }
                final e = snapshot.data!;
                return Text(
                  'X: ${(e.x - offsets[0]).toStringAsFixed(2)}  '
                  'Y: ${(e.y - offsets[1]).toStringAsFixed(2)}  '
                  'Z: ${(e.z - offsets[2]).toStringAsFixed(2)}',
                );
              },
            ),
            const SizedBox(height: 20),
            const Text('Gyroscope', style: TextStyle(fontWeight: FontWeight.bold)),
            StreamBuilder<GyroscopeEvent>(
              stream: gyroscopeEventStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Text('Waiting for gyroscope data...');
                }
                final e = snapshot.data!;
                return Text(
                  'X: ${e.x.toStringAsFixed(2)}  '
                  'Y: ${e.y.toStringAsFixed(2)}  '
                  'Z: ${e.z.toStringAsFixed(2)}',
                );
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calibrating ? null : _calibrate,
              child: Text(_calibrating ? 'Hold still...' : 'Calibrate Sensors'),
            ),
            Text('Offsets: ${offsets.map((o) => o.toStringAsFixed(2)).join(', ')}'),
          ],
        ),
      ),
    );
  }
}
