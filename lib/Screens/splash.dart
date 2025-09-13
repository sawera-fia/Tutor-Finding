import 'package:flutter/material.dart';
import 'package:trystuddy/Screens/RoleBasedWrapper.dart'; // ✅ correct import

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RoleBasedWrapper(), // ❌ remove const if RoleBasedWrapper is not const
        ),
      );
    });
  }                                                                                                                                      


  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          "Studdy Buddy",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

