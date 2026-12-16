// Lab 5 Task 5 - presence
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

// Lab 5 Task 5 - presence in Realtime Database
class PresenceService {
  static StreamSubscription<DatabaseEvent>? _sub;

  static DatabaseReference? get _ref {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return FirebaseDatabase.instance.ref('status/${user.uid}');
  }

  static void start() {
    _sub?.cancel();
    _sub = FirebaseDatabase.instance.ref('.info/connected').onValue.listen((event) async {
      if (event.snapshot.value != true) return;
      final ref = _ref;
      if (ref == null) return;
      // FIRST tell the server what to do when we disappear ...
      await ref.onDisconnect().set({
        'state': 'offline',
        'lastSeen': ServerValue.timestamp,
      });
      // ... ONLY THEN say we are online
      setOnline();
    });
  }

  static void setOnline() {
    _ref?.set({'state': 'online', 'lastSeen': ServerValue.timestamp});
  }

  static void setOffline() {
    _ref?.set({'state': 'offline', 'lastSeen': ServerValue.timestamp});
  }

  // Lab 5 Task 5.5 - call before signOut()
  static Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    await _ref?.onDisconnect().cancel();
    await _ref?.set({'state': 'offline', 'lastSeen': ServerValue.timestamp});
  }
}
