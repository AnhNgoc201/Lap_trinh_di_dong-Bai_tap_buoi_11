import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  static const primary = Color(0xFF6C5CE7);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 48,
            backgroundColor: primary.withOpacity(0.15),
            child: Text(
              (user?.displayName ?? user?.email ?? 'U')[0].toUpperCase(),
              style: const TextStyle(fontSize: 36, color: primary,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Text(user?.displayName ?? 'User',
              style: const TextStyle(fontSize: 20,
                  fontWeight: FontWeight.bold)),
          Text(user?.email ?? '',
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 32),
          _tile(Icons.person_outline, 'Thông tin cá nhân', () {}),
          _tile(Icons.security, 'Bảo mật', () {}),
          _tile(Icons.notifications_outlined, 'Thông báo', () {}),
          _tile(Icons.help_outline, 'Hỗ trợ', () {}),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất',
                style: TextStyle(color: Colors.red)),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ]),
      ),
    );
  }

  Widget _tile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: primary),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: onTap,
    );
  }
}