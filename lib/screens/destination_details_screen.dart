// Lab 7 - Hero: the flag flies from the list to this screen
import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../widgets/flag_image.dart';

class DestinationDetailsScreen extends StatelessWidget {
  final Destination destination;
  const DestinationDetailsScreen({super.key, required this.destination});

  @override
  Widget build(BuildContext context) {
    final d = destination;
    return Scaffold(
      appBar: AppBar(title: Text(d.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'flag-${d.name}', // the SAME tag as the list
              child: FlagImage(url: d.flagUrl, width: 240),
            ),
            const SizedBox(height: 20),
            Text('Capital: ${d.capital}'),
            Text('Region: ${d.region}'),
            Text('Population: ${d.population}'),
          ],
        ),
      ),
    );
  }
}
