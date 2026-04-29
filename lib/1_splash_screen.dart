// ignore_for_file: use_build_context_synchronously, file_names, library_private_types_in_public_api, use_key_in_widget_constructors, prefer_const_constructors

import 'dart:async';
import 'package:flutter/material.dart';
import '../2_Choose_Profile.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome();
  }

  _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 5), () {});
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => ChooseProfilePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 52, 0, 148),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo2.png', // Replace with your logo asset
              height: 120,
            ),
            const SizedBox(height: 20),
            const Text(
              'Secure-Ballot',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 255, 255, 255), // Dark purple color
              ),
            ),
          ],
        ),
      ),
    );
  }
}
