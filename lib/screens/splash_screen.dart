import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Dá tempo da animação "respirar" um pouco
    await Future.delayed(const Duration(milliseconds: 900));

    final prefs = await SharedPreferences.getInstance();
    final showIntro = prefs.getBool('showIntro') ?? true;
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (showIntro) {
      Navigator.pushReplacementNamed(context, '/intro');
      return;
    }

    if (user == null) {
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Lottie.asset(
          'assets/lottie/splash.json',
          width: 220,
          repeat: true,
        ),
      ),
    );
  }
}