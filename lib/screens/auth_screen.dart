// lib/screens/auth_screen.dart
import 'package:flutter/material.dart';
import 'package:tailor_sync_app/services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  // Handle user sign in
  Future<void> _signIn() async {
    final userCredential = await _authService.signInWithEmailAndPassword(
      _emailController.text,
      _passwordController.text,
    );
    if (userCredential != null) {
      // Navigate to the next screen (e.g., the home screen)
      // ignore: avoid_print
      print('Signed in successfully!');
    } else {
      // Show an error message to the user
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to sign in. Check your credentials.'),
        ),
      );
    }
  }

  // Handle user sign up
  Future<void> _signUp() async {
    final userCredential = await _authService.signUpWithEmailAndPassword(
      _emailController.text,
      _passwordController.text,
    );
    if (userCredential != null) {
      // ignore: avoid_print
      print('Signed up successfully!');
    } else {
      ScaffoldMessenger.of(
        // ignore: use_build_context_synchronously
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to sign up.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TailorSync'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _signIn, child: const Text('Sign In')),
            TextButton(
              onPressed: _signUp,
              child: const Text('Create an Account'),
            ),
          ],
        ),
      ),
    );
  }
}
