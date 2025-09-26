import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool rememberPassword = false;
  bool obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _loadRememberedCredentials();
  }

  Future<void> _loadRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final savedPassword = prefs.getString('saved_password');
    final savedRemember = prefs.getBool('remember_password') ?? false;

    if (savedRemember && savedEmail != null && savedPassword != null) {
      setState(() {
        emailController.text = savedEmail;
        passwordController.text = savedPassword;
        rememberPassword = true;
      });
    }
  }

  Future<void> _saveRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberPassword) {
      await prefs.setString('saved_email', emailController.text.trim());
      await prefs.setString('saved_password', passwordController.text.trim());
      await prefs.setBool('remember_password', true);
    } else {
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
      await prefs.setBool('remember_password', false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String msg) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  InputDecoration _inputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.indigo),
        borderRadius: BorderRadius.circular(12),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Image.asset('assets/image.png', height: 80),
                  const SizedBox(height: 24),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: _inputDecoration('Email', 'Enter your email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    textInputAction: TextInputAction.done,
                    decoration: _inputDecoration('Password', 'Enter your password').copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => obscurePassword = !obscurePassword),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: rememberPassword,
                        onChanged: (val) => setState(() => rememberPassword = val ?? false),
                      ),
                      const Text("Remember Password"),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      try {
                        debugPrint('🔹 Attempting login for ${emailController.text}');
                        await _saveRememberedCredentials();

                        final result = await AuthService.login(
                          emailController.text.trim(),
                          passwordController.text.trim(),
                        );

                        if (!context.mounted) return;

                        if (result != null) {
                          final user = result['user'] as User;
                          final role = result['role'];

                          debugPrint(' Login successful. Role: $role');
                          _showMessage('Welcome back, ${user.email}!');

                          if (role == 'admin') {
                            Navigator.pushReplacementNamed(context, '/adminDashboard');
                          } else {
                            Navigator.pushReplacementNamed(context, '/dashboard');
                          }
                        } else {
                          _showMessage('Login failed. Check your credentials or verify your email.');
                        }
                      } catch (e, st) {
                        debugPrint(' Login error: $e');
                        debugPrintStack(stackTrace: st);
                        String msg = 'Login failed';
                        if (e is FirebaseAuthException) {
                          msg = e.message ?? msg;
                        } else {
                          msg = e.toString();
                        }
                        _showMessage(msg);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo[900],
                      foregroundColor: Colors.white, // make "Log In" text white
                      minimumSize: const Size(double.infinity, 48),
                    ),
                    child: const Text("Log In"),
                  ),
                  const SizedBox(height: 16),
                  const Text("or continue with"),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        debugPrint('🔹 Google login start');
                        final user = await AuthService.signInWithGoogle();
                        debugPrint(' Google user: $user');

                        if (!context.mounted) return;
                        if (user != null) {
                          debugPrint('🚀 Navigating to /dashboard');
                          _showMessage('Signed in as ${user.email}');
                          Navigator.pushReplacementNamed(context, '/dashboard');
                        } else {
                          _showMessage('Google Sign-In failed: user is null');
                        }
                      } catch (e, st) {
                        debugPrint(' Google Sign‑In error: $e');
                        debugPrintStack(stackTrace: st);
                        String msg = 'Google Sign-In failed';
                        if (e is FirebaseAuthException) {
                          msg = e.message ?? msg;
                        } else {
                          msg = e.toString();
                        }
                        _showMessage(msg);
                      }
                    },
                    icon: const Icon(Icons.g_mobiledata),
                    label: const Text("Google"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.grey),
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    child: const Text("Don’t have an account? Signup"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
