// Lab 5 Task 4 (live profile) + Lab 6 Task 1.4 (sensors icon) + Lab 8 Task 1.5 (DarkModeTile)
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../main.dart';
import '../services/presence_service.dart';
import '../widgets/dark_mode_tile.dart';
import 'sensor_lab_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profile;
  bool loaded = false;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();
    final user = firebaseReady ? FirebaseAuth.instance.currentUser : null;
    if (user == null) {
      loaded = true; // nothing to listen to
      return;
    }
    // Lab 5 Task 4.3 - listen live
    _sub = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snapshot) {
      if (!mounted) return;
      setState(() {
        profile = snapshot.data();
        loaded = true;
      });
    });
  }

  @override
  void dispose() {
    _sub?.cancel(); // Lab 5 Task 4.4
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget oldBody;
    if (!loaded) {
      oldBody = const Center(child: CircularProgressIndicator());
    } else if (profile == null) {
      oldBody = const Center(child: Text('No profile yet'));
    } else {
      oldBody = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Name: ${profile!['name']}'),
          Text('Email: ${profile!['email']}'),
          Text('Phone: ${profile!['phone']}'),
          Text('Travel style: ${profile!['travelStyle']}'),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          // Lab 6 Task 1.4
          IconButton(
            icon: const Icon(Icons.sensors),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SensorLabScreen())),
          ),
          // Lab 5 Task 4.6 + 5.5 - sign out
          if (firebaseReady)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await PresenceService.stop();
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }
              },
            ),
        ],
      ),
      // Lab 8 Task 1.5 - Column [DarkModeTile, Expanded(old body)]
      body: Column(
        children: [
          const DarkModeTile(),
          Expanded(child: Padding(padding: const EdgeInsets.all(16), child: oldBody)),
        ],
      ),
    );
  }
}
