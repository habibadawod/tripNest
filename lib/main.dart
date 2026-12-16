import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/sign_up_screen.dart';
import 'services/presence_service.dart';
import 'state/favorites_cubit.dart';
import 'state/theme_controller.dart';

// true once Firebase started (Lab 5). If it is not set up yet,
// the app still runs Labs 2-4 and 6-8 without it.
bool firebaseReady = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lab 5 Task 1.3 - start Firebase before runApp
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    firebaseReady = true;
    // Lab 5 Task 5.3 - returning user is online at launch
    if (FirebaseAuth.instance.currentUser != null) PresenceService.start();
  } catch (e) {
    print('Firebase not ready: $e');
  }

  // Lab 8 Task 2.2 - shared state above the whole app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()), // Lab 8 Task 1
        BlocProvider(create: (_) => FavoritesCubit()..load()), // Lab 8 Task 2
      ],
      child: const WanderlyApp(),
    ),
  );
}

// Lab 2 Task 2 made this a StatefulWidget with _themeMode + _toggleTheme().
// Lab 8 moved the theme into ThemeController, so that code is gone.
// It stays a StatefulWidget for the lifecycle observer (Lab 5 Task 5.4).
class WanderlyApp extends StatefulWidget {
  const WanderlyApp({super.key});

  @override
  State<WanderlyApp> createState() => _WanderlyAppState();
}

class _WanderlyAppState extends State<WanderlyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Lab 5 Task 5.4 - online / offline with the app lifecycle
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('Lifecycle: $state');
    if (!firebaseReady) return;
    if (state == AppLifecycleState.resumed) PresenceService.setOnline();
    if (state == AppLifecycleState.paused) PresenceService.setOffline();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Lab 2 Task 1.3
      // Lab 2 Task 2.2 - light + dark theme
      theme: ThemeData(colorSchemeSeed: const Color(0xFF0F5A50)),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F5A50),
        brightness: Brightness.dark,
      ),
      // Lab 8 Task 1.3 - watch: rebuilds when the theme changes
      themeMode: context.watch<ThemeController>().mode,
      home: const StartScreen(),
    );
  }
}

// Lab 2 Task 1 - Start Screen
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F5A50),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white,
              child: Icon(Icons.travel_explore, size: 50, color: Color(0xFF0F5A50)),
            ),
            const SizedBox(height: 20),
            const Text('Wanderly',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
            const Text('Discover your next adventure',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // Lab 2: pushed DestinationsScreen
                // Lab 3: pushed SignUpScreen
                // Lab 5: AuthScreen if signed out, else openAfterAuth
                if (!firebaseReady) {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const SignUpScreen()));
                } else if (FirebaseAuth.instance.currentUser == null) {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AuthScreen()));
                } else {
                  openAfterAuth(context);
                }
              },
              child: const Text('Start Exploring'),
            ),
            // Lab 2 Task 2.3 - Toggle theme (Lab 8 Task 1.4: read in a callback)
            TextButton(
              onPressed: () => context.read<ThemeController>().toggle(),
              child: const Text('Toggle theme', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
