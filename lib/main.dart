import 'package:flutter/material.dart';
import 'screens/home_map_screen.dart';
import 'screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'widgets/splash_screen.dart'; // This is now handled by AuthGate
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const FloodGuardApp());
}

class FloodGuardApp extends StatelessWidget {
  const FloodGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: '/map',
        // The AuthGate is now the entry point of the app.
        home: const AuthGate(),
        routes: {
          // We keep this route in case it's used elsewhere.
          '/map': (context) => const HomeMapScreen(),
        });
  }
}

/// The AuthGate listens to Firebase auth state changes and decides which
/// screen to show to the user.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // While waiting for the auth state, show a loading spinner.
        // This replaces the old SplashScreen.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If the snapshot has data, the user is logged in.
        if (snapshot.hasData) {
          return const HomeMapScreen();
        }

        // If there's no data, the user is logged out.
        return const LoginScreen(isTaglish: false, isDarkMode: false);
      },
    );
  }
}
