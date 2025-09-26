import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChangeUsernamePage extends StatefulWidget {
  const ChangeUsernamePage({super.key});

  @override
  State<ChangeUsernamePage> createState() => _ChangeUsernamePageState();
}

class _ChangeUsernamePageState extends State<ChangeUsernamePage> {
  String displayUsername = 'Loading...';
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();

  bool showPasswordField = false;
  bool isVerified = false; // <-- used to switch UI

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    final phone = user?.phoneNumber;

    setState(() {
      if (email != null && email.isNotEmpty) {
        displayUsername = _getMaskedEmail(email);
      } else if (phone != null && phone.isNotEmpty) {
        displayUsername = _getMaskedPhone(phone);
      } else {
        displayUsername = 'Unknown';
      }
    });
  }

  String _getMaskedEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    final domain = parts[1];
    final visible = name.length >= 4 ? name.substring(name.length - 4) : name;
    final masked = '*' * (name.length - visible.length) + visible;
    return '$masked@$domain';
  }

  String _getMaskedPhone(String phoneNumber) {
    if (phoneNumber.startsWith('+63')) {
      phoneNumber = '0${phoneNumber.substring(3)}';
    }
    if (phoneNumber.length != 11 || !phoneNumber.startsWith('09')) {
      return 'Invalid number';
    }
    return '${phoneNumber.substring(0, 2)}** *** ${phoneNumber.substring(7)}';
  }

  Future<void> _verifyPassword() async {
    final user = FirebaseAuth.instance.currentUser;
    final password = passwordController.text.trim();

    try {
      final cred = EmailAuthProvider.credential(
        email: user?.email ?? '',
        password: password,
      );
      await user?.reauthenticateWithCredential(cred);

      setState(() {
        isVerified = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect password.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: AppBar(
        title: const Text('Account Management', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: isVerified ? _buildVerifiedScreen() : _buildInitialScreen(),
    );
  }

  Widget _buildInitialScreen() {
    return RefreshIndicator(
      onRefresh: _loadUser,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Username', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            Text(displayUsername, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    if (showPasswordField) ...[
                      const Text('Enter Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: 'Password',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    ElevatedButton(
                      onPressed: () {
                        if (!showPasswordField) {
                          setState(() {
                            showPasswordField = true;
                          });
                        } else {
                          _verifyPassword();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A2530),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        showPasswordField ? 'Enter' : 'Change',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVerifiedScreen() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Username',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: usernameController,
            decoration: InputDecoration(
              hintText: 'Enter your Email or Mobile Number',
              filled: true,
              fillColor: Colors.grey.shade300,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              // Do something when verify is clicked
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Verification sent!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A2530),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'Verify',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
