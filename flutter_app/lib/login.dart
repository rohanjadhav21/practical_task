import 'package:flutter/material.dart';
import 'api.dart';
import 'home.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> login() async {
    setState(() => loading = true);
    try {
      final result = await Api.login(email.text.trim(), password.text);
      if (!mounted) return;
      if (result['token'] != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        showMessage(result['message'] ?? 'Login failed');
      }
    } catch (e) {
      if (mounted) showMessage(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.task_alt, size: 64),
          TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: loading ? null : login,
            child: Text(loading ? 'Please wait...' : 'Login'))),
          TextButton(onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const RegisterScreen())),
            child: const Text('Create account')),
        ]),
      ),
    );
  }
}
