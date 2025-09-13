// lib/screens/auth/SignUp.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trystuddy/services/auth_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _classLevelController = TextEditingController();
  final _subjectController = TextEditingController();

  String _role = 'student'; // default
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  Future<void> _signUp() async {
    if (_isLoading) return; // guard against double taps
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final classLevel = _classLevelController.text.trim();
    final subject = _subjectController.text.trim();

    print('🔄 Attempting sign-up for $email as $_role...');

    try {
      // 1) Create Firebase Auth user
      final user = await _authService.signUp(email, password);
      if (user == null) {
        print('❌ signUp returned null for $email');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign-up failed. Please try again.')),
        );
        setState(() => _isLoading = false);
        return;
      }

      print('🎉 Firebase created account for ${user.email} (uid: ${user.uid})');

      // 2) Prepare user data for Firestore
      final Map<String, dynamic> userData = {
        'name': name,
        'email': email,
        'role': _role,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (_role == 'student') userData['classLevel'] = classLevel;
      if (_role == 'tutor') userData['subject'] = subject;

      // 3) Write to Firestore
      print('📡 Writing user data to Firestore for uid: ${user.uid} ...');
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(userData);
      print('✅ Firestore write complete for ${user.uid}');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Signed up as $_role: ${user.email} 🎉')),
      );

      // 4) Close signup screen so RoleBasedWrapper (top-level) can detect auth change
      Navigator.pop(context);
    } catch (e, s) {
      print('❌ Error during sign-up: $e\n$s');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sign-up failed: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _classLevelController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Full name"),
                  validator: (v) => v == null || v.trim().isEmpty ? "Enter name" : null,
                ),
                const SizedBox(height: 12),

                // Email
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: "Email"),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return "Enter email";
                    if (!v.contains('@')) return "Enter valid email";
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Password
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                  validator: (v) => (v == null || v.length < 6) ? "Password must be 6+ chars" : null,
                ),
                const SizedBox(height: 12),

                // Role selector
                DropdownButtonFormField<String>(
                  value: _role,
                  decoration: const InputDecoration(labelText: "Role"),
                  items: const [
                    DropdownMenuItem(value: "student", child: Text("Student")),
                    DropdownMenuItem(value: "tutor", child: Text("Tutor")),
                  ],
                  onChanged: (val) => setState(() => _role = val ?? 'student'),
                ),
                const SizedBox(height: 12),

                // Conditional extra fields
                if (_role == 'student')
                  TextFormField(
                    controller: _classLevelController,
                    decoration: const InputDecoration(labelText: "Class level"),
                    validator: (v) {
                      if (_role == 'student' && (v == null || v.trim().isEmpty)) {
                        return "Enter class level";
                      }
                      return null;
                    },
                  ),
                if (_role == 'tutor')
                  TextFormField(
                    controller: _subjectController,
                    decoration: const InputDecoration(labelText: "Subject expertise"),
                    validator: (v) {
                      if (_role == 'tutor' && (v == null || v.trim().isEmpty)) {
                        return "Enter subject expertise";
                      }
                      return null;
                    },
                  ),

                const SizedBox(height: 20),

                // Sign Up button (disabled while loading)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signUp,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text("Sign Up"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
