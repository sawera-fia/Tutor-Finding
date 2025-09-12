import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'screens/student_dashboard.dart';
import 'Screens/tutor_dashboard.dart';
import 'screens/splash.dart'; // splash screen
import 'screens/authentication.dart'; // fallback login/signup

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Studdy Buddy',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const SplashScreen(), // start with splash
    );
  }
}

class RoleBasedWrapper extends StatelessWidget {
  const RoleBasedWrapper({super.key});

  Future<Widget> _getHome() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return const AuthenticationPage(); // ✅ not LoginScreen

    var snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (snap.exists) {
      if (snap['role'] == 'tutor') {
        return const TutorDashboard();
      }
      return const StudentDashboard();
    } else {
      return const AuthenticationPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _getHome(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text("Error loading user")),
          );
        } else {
          return snapshot.data!;
        }
      },
    );
  }
}
