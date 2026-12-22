import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wifi_threat_map/app.dart';
import 'login.dart';
// TODO: apni WifiThreatMapApp wali file ka import yahan lagao
// import 'wifi_threat_map_app.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  static const bg = Color(0xFF5A6577);
  static const blue = Color(0xFF5AA9E6);

  Future<void> _signup() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty || _password.text.isEmpty) {
      _msg('Saray fields bharo');
      return;
    }
    if (_password.text != _confirm.text) {
      _msg('Password match nahi ho raha');
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      await cred.user?.updateDisplayName(_name.text.trim());
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WifiThreatMapApp()),
      );
    } on FirebaseAuthException catch (e) {
      _msg(e.message ?? 'Signup failed');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Widget _field(TextEditingController c, String hint, IconData icon, {bool pass = false}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: c,
        obscureText: pass ? _obscure : false,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: Icon(icon, color: blue),
          suffixIcon: pass ? IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
            onPressed: () => setState(() => _obscure = !_obscure),
          ) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              const Text('Create Account', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Sign up to continue', style: TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(height: 40),
              const Center(child: Icon(Icons.wifi, size: 90, color: blue)),
              const SizedBox(height: 40),
              _field(_name, 'Full Name', Icons.person_outline),
              const SizedBox(height: 16),
              _field(_email, 'Email', Icons.email_outlined),
              const SizedBox(height: 16),
              _field(_password, 'Password', Icons.lock_outline, pass: true),
              const SizedBox(height: 16),
              _field(_confirm, 'Confirm Password', Icons.lock_outline, pass: true),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _signup,
                  style: ElevatedButton.styleFrom(backgroundColor: blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), elevation: 0),
                  child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Sign Up', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                  child: const Text.rich(TextSpan(
                    text: 'Already have an account? ',
                    style: TextStyle(color: Colors.white70),
                    children: [TextSpan(text: 'Login', style: TextStyle(color: blue, fontWeight: FontWeight.bold))],
                  )),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}