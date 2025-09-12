import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  String name = "";
  String email = "";
  String password = "";
  String role = "student"; // default
  String subject = ""; // for tutors
  String classLevel = ""; // for students

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      try {
        UserCredential userCred =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        // prepare user data
        Map<String, dynamic> userData = {
          'name': name,
          'email': email,
          'role': role,
          'createdAt': DateTime.now(),
        };

        if (role == "student") {
          userData['classLevel'] = classLevel;
        } else if (role == "tutor") {
          userData['subject'] = subject;
        }

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCred.user!.uid)
            .set(userData);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Signed up as $role with $email")),
        );

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: "Name"),
                  onChanged: (val) => name = val,
                  validator: (val) => val!.isEmpty ? "Enter name" : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: "Email"),
                  onChanged: (val) => email = val,
                  validator: (val) => val!.isEmpty ? "Enter email" : null,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                  onChanged: (val) => password = val,
                  validator: (val) =>
                      val!.length < 6 ? "Password must be 6+ chars" : null,
                ),
                DropdownButtonFormField<String>(
                  value: role,
                  items: const [
                    DropdownMenuItem(value: "student", child: Text("Student")),
                    DropdownMenuItem(value: "tutor", child: Text("Tutor")),
                  ],
                  onChanged: (val) => setState(() => role = val!),
                  decoration: const InputDecoration(labelText: "Role"),
                ),

                // Extra fields depending on role
                if (role == "student")
                  TextFormField(
                    decoration: const InputDecoration(labelText: "Class Level"),
                    onChanged: (val) => classLevel = val,
                    validator: (val) =>
                        role == "student" && val!.isEmpty ? "Enter class level" : null,
                  ),
                if (role == "tutor")
                  TextFormField(
                    decoration:
                        const InputDecoration(labelText: "Subject Expertise"),
                    onChanged: (val) => subject = val,
                    validator: (val) =>
                        role == "tutor" && val!.isEmpty ? "Enter subject" : null,
                  ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _signUp,
                  child: const Text("Sign Up"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
