// Lab 5 Task 6 - Travel Buddies (Firestore + Realtime Database)
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../data/last_seen.dart';

// Lab 5 Task 6.2 - travelers from Firestore
class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Buddies')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('users').orderBy('name').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No travelers yet'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) => BuddyRow(id: docs[index].id, data: docs[index].data()),
          );
        },
      ),
    );
  }
}

// Lab 5 Task 6.3 - each row listens to its own status in Realtime Database
class BuddyRow extends StatelessWidget {
  final String id;
  final Map<String, dynamic> data;
  const BuddyRow({super.key, required this.id, required this.data});

  @override
  Widget build(BuildContext context) {
    final isMe = id == FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<DatabaseEvent>(
      stream: FirebaseDatabase.instance.ref('status/$id').onValue,
      builder: (context, snapshot) {
        final value = snapshot.data?.snapshot.value as Map?;
        final online = value?['state'] == 'online';
        final status = online ? 'Online' : 'Last seen ${lastSeenText(value?['lastSeen'] as int?)}';
        return ListTile(
          leading: Icon(Icons.circle, size: 14, color: online ? Colors.green : Colors.grey),
          title: Text('${data['name']}${isMe ? ' (you)' : ''}'),
          subtitle: Text('${data['travelStyle']} - $status'),
        );
      },
    );
  }
}
