import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:wifi_threat_map/app.dart';
import 'signup.dart';
// TODO: apni WifiThreatMapApp wali file ka import yahan lagao
// import 'wifi_threat_map_app.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  static const bg = Color(0xFF5A6577);
  static const blue = Color(0xFF5AA9E6);

  Future<void> _login() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _msg('Email aur Password likho');
      return;
    }
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WifiThreatMapApp()),
      );
    } on FirebaseAuthException catch (e) {
      _msg(e.message ?? 'Login failed');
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
        keyboardType: pass ? TextInputType.visiblePassword : TextInputType.emailAddress,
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
              const Text('Welcome Back', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Login to continue', style: TextStyle(color: Colors.white70, fontSize: 15)),
              const SizedBox(height: 50),
              const Center(child: Icon(Icons.wifi, size: 90, color: blue)),
              const SizedBox(height: 50),
              _field(_email, 'Email', Icons.email_outlined),
              const SizedBox(height: 16),
              _field(_password, 'Password', Icons.lock_outline, pass: true),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    if (_email.text.trim().isEmpty) { _msg('Pehle Email likho'); return; }
                    await FirebaseAuth.instance.sendPasswordResetEmail(email: _email.text.trim());
                    _msg('Password reset email bhej di hai');
                  },
                  child: const Text('Forgot Password?', style: TextStyle(color: blue)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)), elevation: 0),
                  child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Login', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupPage())),
                  child: const Text.rich(TextSpan(
                    text: "Don't have an account? ",
                    style: TextStyle(color: Colors.white70),
                    children: [TextSpan(text: 'Sign Up', style: TextStyle(color: blue, fontWeight: FontWeight.bold))],
                  )),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}