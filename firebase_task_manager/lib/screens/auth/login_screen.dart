import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signIn(_email.text, _password.text);
    if (!mounted) return;
    if (!ok) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error ?? 'Sign in failed')));
  }
  Future<void> _google() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.googleSignIn();
    if (!mounted) return;
    if (!ok) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error ?? 'Google sign in failed')));
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().isLoading;
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(26), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Icon(Icons.check_circle_rounded, size: 62, color: Color(0xFF5B5FEF)),
      const SizedBox(height: 22), const Text('Welcome back!', textAlign: TextAlign.center, style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('Sign in to manage your tasks', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 34), const Text('Email address', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8),
      TextFormField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'name@example.com', prefixIcon: Icon(Icons.email_outlined)), validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
      const SizedBox(height: 18), const Text('Password', style: TextStyle(fontWeight: FontWeight.w600)), const SizedBox(height: 8),
      TextFormField(controller: _password, obscureText: _hide, decoration: InputDecoration(hintText: 'Enter your password', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => _hide = !_hide), icon: Icon(_hide ? Icons.visibility_off : Icons.visibility))), validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null),
      const SizedBox(height: 24), FilledButton(onPressed: loading ? null : _login, style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)), child: loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Sign In')),
      const SizedBox(height: 14), OutlinedButton.icon(onPressed: loading ? null : _google, icon: const Icon(Icons.g_mobiledata, size: 28), label: const Text('Continue with Google'), style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14))),
      const SizedBox(height: 22), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text("Don't have an account? "), TextButton(onPressed: () => Navigator.pushNamed(context, '/signup'), child: const Text('Sign up'))]),
    ]))))));
  }
}
