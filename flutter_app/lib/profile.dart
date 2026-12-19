import 'package:flutter/material.dart';
import 'api.dart';
import 'login.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final oldPassword = TextEditingController();
  final newPassword = TextEditingController();
  bool loading = true;

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    try {
      final user = await Api.profile();
      name.text = user['name'] ?? '';
      email.text = user['email'] ?? '';
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> update() async {
    try {
      await Api.updateProfile(name.text.trim(), email.text.trim());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> changePassword() async {
    try {
      await Api.changePassword(oldPassword.text, newPassword.text);
      oldPassword.clear(); newPassword.clear();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> logout() async {
    await Api.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  @override
  void dispose() {
    name.dispose(); email.dispose(); oldPassword.dispose(); newPassword.dispose(); super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('My Profile')),
      body: loading ? const Center(child: CircularProgressIndicator()) :
      ListView(padding: const EdgeInsets.all(20), children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Name')),
        TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: update, child: const Text('Update profile')),
        const Divider(height: 35),
        const Text('Change password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextField(controller: oldPassword, obscureText: true, decoration: const InputDecoration(labelText: 'Current password')),
        TextField(controller: newPassword, obscureText: true, decoration: const InputDecoration(labelText: 'New password (8+ characters)')),
        ElevatedButton(onPressed: changePassword, child: const Text('Change password')),
        const Divider(height: 35),
        OutlinedButton.icon(onPressed: logout, icon: const Icon(Icons.logout), label: const Text('Logout')),
      ]));
  }
}
