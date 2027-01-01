import 'package:flutter/material.dart';
import 'package:otlop_app/screens/home_screen.dart';
import 'package:otlop_app/screens/onboarding_screen.dart';
import 'package:otlop_app/services/api_client.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiClient.loadSession();
  runApp(OtlopApp(startAtHome: ApiClient.isLoggedIn));
}

class OtlopApp extends StatelessWidget {
  const OtlopApp({this.startAtHome = false, super.key});

  final bool startAtHome;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: startAtHome ? const HomeScreen() : const OnboardingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
