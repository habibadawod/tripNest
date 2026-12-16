// Lab 2 Task 3 (list) -> Lab 3 Task 7 (live data) -> Lab 4 (favorites, cache, MVVM)
// -> Lab 5/6/7 (AppBar icons, shake, Hero, heart animation) -> Lab 8 (Cubit)
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../data/calibration_store.dart';
import '../destinations_view_model.dart';
import '../main.dart';
import '../models/destination.dart';
import '../state/favorites_cubit.dart';
import '../widgets/flag_image.dart';
import 'bucket_list_screen.dart';
import 'buddies_screen.dart';
import 'cafes_screen.dart';
import 'destination_details_screen.dart';
import 'profile_screen.dart';
import 'study_buddy_screen.dart';

// Lab 2 Task 3.1 used a fixed list like:
// final destinations = [{'name': 'Tokyo, Japan', 'category': 'City break'}, ...];
// Lab 3 replaced it with data from the API.

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  // Lab 4 Task 5 - the ViewModel owns the data
  final viewModel = DestinationsViewModel();

  // Lab 6 Task 3.1 - shake
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const double _threshold = 12;
  DateTime _lastShake = DateTime(2000);
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    viewModel.load();
    _loadOffsets();
    _shakeSub = accelerometerEventStream().listen(
      _onAccel,
      onError: (e) => print('No accelerometer: $e'),
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadOffsets() async {
    _offsets = await CalibrationStore.load();
  }

  // Lab 6 Task 3.2 + 3.3
  void _onAccel(AccelerometerEvent e) {
    final x = e.x - _offsets[0];
    final y = e.y - _offsets[1];
    final z = e.z - _offsets[2];
    final force = sqrt(x * x + y * y + z * z);
    if ((force - 9.81).abs() < _threshold) return;

    final now = DateTime.now();
    if (now.difference(_lastShake).inSeconds < 1) return; // too soon
    if (ModalRoute.of(context)?.isCurrent != true) return; // another screen on top
    if (_dialogOpen) return;
    if (viewModel.destinations.isEmpty) return;
    _lastShake = now;
    _surprise();
  }

  // Lab 6 Task 3.4 (Lab 8 Task 2.5: capture the Cubit before showDialog)
  Future<void> _surprise() async {
    final list = viewModel.destinations;
    final d = list[Random().nextInt(list.length)];
    final favorites = context.read<FavoritesCubit>();
    _dialogOpen = true;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(d.name),
        content: FlagImage(url: d.flagUrl, width: 120),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _surprise();
            },
            child: const Text('Shake again'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!favorites.state.contains(d.name)) favorites.toggle(d.name);
              Navigator.pop(context);
            },
            child: const Text('Save to Bucket List'),
          ),
        ],
      ),
    );
    _dialogOpen = false;
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Destinations'),
        actions: [
          // Lab 4 Task 3.3 (Lab 8 Task 2.6: read the Cubit's state once)
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              final saved = context.read<FavoritesCubit>().state;
              _open(BucketListScreen(
                savedDestinations: viewModel.destinations
                    .where((d) => saved.contains(d.name))
                    .toList(),
              ));
            },
          ),
          // Lab 5 Task 4.7 (Lab 6 Task 3.5: await, then reload offsets)
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () async {
              await Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
              _loadOffsets();
            },
          ),
          // Lab 5 Task 6.4
          if (firebaseReady)
            IconButton(
              icon: const Icon(Icons.groups),
              onPressed: () => _open(const BuddiesScreen()),
            ),
          // Lab 6 Task 4.8
          IconButton(
            icon: const Icon(Icons.local_cafe),
            onPressed: () => _open(const CafesScreen()),
          ),
          // Lab 7 - the midterm app (it has the animations button inside)
          IconButton(
            icon: const Icon(Icons.school),
            onPressed: () => _open(const SessionsScreen()),
          ),
        ],
      ),
      // Lab 4 Task 5.3 - ListenableBuilder on the ViewModel
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          // Lab 4 Task 4.6 - data first, then error, then spinner (Lab 3 Task 7.5)
          if (viewModel.destinations.isEmpty) {
            return viewModel.error != null
                ? Center(child: Text(viewModel.error!))
                : const Center(child: CircularProgressIndicator());
          }
          // Lab 8 Task 2.4 - BlocBuilder rebuilds when favorites change
          return BlocBuilder<FavoritesCubit, Set<String>>(
            builder: (context, favoriteNames) => ListView.builder(
              itemCount: viewModel.destinations.length,
              itemBuilder: (context, index) {
                final Destination d = viewModel.destinations[index];
                final isFavorite = favoriteNames.contains(d.name);
                return ListTile(
                  // Lab 7 - Hero (unique tag per row)
                  leading: Hero(tag: 'flag-${d.name}', child: FlagImage(url: d.flagUrl)),
                  title: Text(d.name),
                  subtitle: Text('${d.capital} - ${d.region} - ${d.population}'),
                  onTap: () => _open(DestinationDetailsScreen(destination: d)),
                  // Lab 4 Task 1 heart, Lab 7 AnimatedSwitcher pop, Lab 8 Cubit toggle
                  trailing: IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFavorite),
                        color: isFavorite ? Colors.red : Colors.grey,
                      ),
                    ),
                    onPressed: () => context.read<FavoritesCubit>().toggle(d.name),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
