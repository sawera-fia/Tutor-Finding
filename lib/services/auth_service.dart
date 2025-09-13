import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream of auth changes (login/logout)
  Stream<User?> get userStream => _auth.authStateChanges();

  Future<User?> signUp(String email, String password) async {
    try {
      print("📡 Connecting to Firebase for sign-up...");
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print("🎉 Firebase created account for ${cred.user?.email}");
      return cred.user;
    } catch (e) {
      print("❌ Error in signUp: $e");
      return null;
    }
  }

  Future<User?> signIn(String email, String password) async {
    try {
      print("📡 Connecting to Firebase for login...");
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print("✅ Firebase responded, user logged in as ${cred.user?.email}");
      return cred.user;
    } catch (e) {
      print("❌ Error in signIn: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      print("🔄 Signing out user...");
      await _auth.signOut();
      print("✅ User signed out successfully");
    } catch (e) {
      print("❌ Error in signOut: $e");
    }
  }
}
