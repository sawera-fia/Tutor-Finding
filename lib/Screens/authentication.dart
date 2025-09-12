import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthenticationPage extends StatefulWidget {
  const AuthenticationPage({super.key});

  @override
  State<AuthenticationPage> createState() => _AuthenticationPageState();
}

class _AuthenticationPageState extends State<AuthenticationPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLogin = true;
  final _authService = AuthService();

  void _authenticate() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

  if (isLogin) {
    var user = await _authService.signIn(email, password);
    if (user != null) {
      print("✅ Logged in with email: ${user.email}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logged in as ${user.email} ✅")),
      );
    }
  } else {
    var user = await _authService.signUp(email, password);
    if (user != null) {
      print("🎉 Signed up with email: ${user.email}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Account created for ${user.email} 🎉")),
      );
    }
  }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLogin ? "Login" : "Register")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _authenticate,
              child: Text(isLogin ? "Login" : "Register"),
            ),
            TextButton(
              onPressed: () {
                setState(() => isLogin = !isLogin);
              },
              child: Text(isLogin
                  ? "Don't have an account? Register"
                  : "Already have an account? Login"),
            ),
          ],
        ),
      ),
    );
  }
}
