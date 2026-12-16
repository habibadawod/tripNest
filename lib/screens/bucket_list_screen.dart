// Lab 4 Task 3 - Bucket List
import 'package:flutter/material.dart';
import '../models/destination.dart';
import '../widgets/flag_image.dart';

// Lab 4 Task 3
class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;
  const BucketListScreen({super.key, required this.savedDestinations});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bucket List')),
      body: ListView.builder(
        itemCount: savedDestinations.length,
        itemBuilder: (context, index) {
          final d = savedDestinations[index];
          return ListTile(
            leading: FlagImage(url: d.flagUrl),
            title: Text(d.name),
            subtitle: Text('${d.capital} - ${d.region}'),
          );
        },
      ),
    );
  }
}
