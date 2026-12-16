// Lab 3 Task 5 - Welcome screen
import 'package:flutter/material.dart';
import 'destinations_screen.dart';

class WelcomeScreen extends StatelessWidget {
  final String name;
  const WelcomeScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.flight_takeoff, size: 80),
            Text('Welcome, $name!',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const Text('Your next trip starts here'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (context) => const DestinationsScreen()));
              },
              child: const Text('Browse Destinations'),
            ),
          ],
        ),
      ),
    );
  }
}
