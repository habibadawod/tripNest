// Lab 6 Task 4 - Cafes Near You
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

// Lab 6 Task 4.2 - Cafe class + list (put real places near you)
class Cafe {
  final String name;
  final double lat;
  final double lng;
  const Cafe(this.name, this.lat, this.lng);
}

const cafes = [
  Cafe('Cafe near ASU Engineering', 30.0647, 31.2780),
  Cafe('Abbassia Coffee', 30.0720, 31.2830),
  Cafe('Tahrir Cafe', 30.0444, 31.2357),
  Cafe('Zamalek Coffee', 30.0626, 31.2197),
];

class CafesScreen extends StatefulWidget {
  const CafesScreen({super.key});

  @override
  State<CafesScreen> createState() => _CafesScreenState();
}

class _CafesScreenState extends State<CafesScreen> {
  Position? position;
  String? error;
  bool approximate = false;
  bool showSettings = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Lab 6 Task 4.3 - the lecture's _determinePosition (4 checks)
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)),
    );
  }

  // Lab 6 Task 4.4
  Future<void> _load() async {
    setState(() {
      position = null;
      error = null;
    });
    try {
      final p = await _determinePosition();
      final accuracy = await Geolocator.getLocationAccuracy();
      setState(() {
        position = p;
        approximate = accuracy == LocationAccuracyStatus.reduced;
      });
    } on TimeoutException {
      setState(() => error = 'Could not get your location in time.');
    } catch (e) {
      setState(() {
        error = e.toString();
        showSettings = error!.contains('disabled') || error!.contains('permanently');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (position == null && error == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(error!, textAlign: TextAlign.center),
            ElevatedButton(onPressed: _load, child: const Text('Try again')),
            if (showSettings)
              TextButton(
                onPressed: () => Geolocator.openAppSettings(),
                child: const Text('Open settings'),
              ),
          ],
        ),
      );
    } else {
      // Lab 6 Task 4.6 - nearest first
      final sorted = [...cafes];
      double dist(Cafe c) => Geolocator.distanceBetween(
          position!.latitude, position!.longitude, c.lat, c.lng);
      sorted.sort((a, b) => dist(a).compareTo(dist(b)));

      body = Column(
        children: [
          // Lab 6 Task 4.7
          Text('Accuracy: ± ${position!.accuracy.toStringAsFixed(0)} m'),
          if (approximate)
            const Text('Approximate location: Check In needs Precise',
                style: TextStyle(color: Colors.red)),
          Expanded(
            child: ListView.builder(
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                final c = sorted[index];
                final meters = dist(c);
                return ListTile(
                  title: Text(c.name),
                  subtitle: Text('${(meters / 1000).toStringAsFixed(2)} km'),
                  trailing: ElevatedButton(
                    onPressed: meters <= 100
                        ? () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Checked in at ${c.name}')))
                        : null,
                    child: const Text('Check In'),
                  ),
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Cafes Near You')),
      body: body,
    );
  }
}
