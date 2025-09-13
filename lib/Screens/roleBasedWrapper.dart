import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'student_dashboard.dart';
import 'tutor_dashboard.dart';
import 'auth/login.dart';

class RoleBasedWrapper extends StatelessWidget {
  const RoleBasedWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Still loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          print("⏳ Checking auth state...");
          return const Center(child: CircularProgressIndicator());
        }

        // User not logged in
        if (!snapshot.hasData) {
          print("🚪 No user logged in → Redirecting to LoginScreen");
          return const LoginScreen();
        }

        final user = snapshot.data!;
        print("✅ User found: ${user.email} (UID: ${user.uid})");

        // Fetch role from Firestore
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              print("⏳ Fetching role for user ${user.uid}...");
              return const Center(child: CircularProgressIndicator());
            }

            if (!roleSnapshot.hasData || !roleSnapshot.data!.exists) {
              print("⚠️ No role data found for ${user.uid} → Sending back to Login");
              return const LoginScreen();
            }

            final role = roleSnapshot.data!['role'];
            print("🎭 Role fetched for ${user.email}: $role");

            if (role == 'tutor') {
              print("📚 Redirecting ${user.email} to TutorDashboard");
              return const TutorDashboard();
            } else {
              print("🎓 Redirecting ${user.email} to StudentDashboard");
              return const StudentDashboard();
            }
          },
        );
      },
    );
  }
}
