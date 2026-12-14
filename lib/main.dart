import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_state.dart';
import 'services/local_store.dart';
import 'services/repository.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';

/// False when the app runs without Firebase configured (local mode).
bool firebaseReady = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    // If you ran `flutterfire configure`, use this instead:
    //   await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // and import 'firebase_options.dart'.
    firebaseReady = true;
  } catch (e) {
    // No google-services.json yet, or no network. The app still works:
    // everything is stored on the device instead of Firestore.
    debugPrint('Firebase not configured, running in local mode: $e');
    firebaseReady = false;
  }

  await LocalStore.load();
  AppState.instance.touchStreak();
  runApp(const SkillUpApp());
}

class SkillUpApp extends StatelessWidget {
  const SkillUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillUp AI',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Gate(),
    );
  }
}

class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) {
      // Local mode: no sign-in, straight into the app.
      return const _UserGate();
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData) return const LoginScreen();
        return const _UserGate();
      },
    );
  }
}

class _UserGate extends StatefulWidget {
  const _UserGate();

  @override
  State<_UserGate> createState() => _UserGateState();
}

class _UserGateState extends State<_UserGate> {
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (firebaseReady) {
      await Repository.load();
    }
    if (mounted) setState(() => _loaded = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final state = AppState.instance;
    if (state.roadmap == null || !state.profile.isComplete) {
      return const OnboardingScreen();
    }
    return const MainShell();
  }
}
