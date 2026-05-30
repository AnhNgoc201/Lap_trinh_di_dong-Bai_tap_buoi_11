import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../../services/wallet_service.dart';
import '../home/dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  static const primary = Color(0xFF6C5CE7);

  Future<void> _register() async {
    if (_name.text.isEmpty || _email.text.isEmpty || _pass.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')));
      return;
    }
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _email.text.trim(), password: _pass.text.trim());

      await cred.user?.updateDisplayName(_name.text.trim());

      // Lưu user vào Realtime Database
      await FirebaseDatabase.instance
          .ref('users/${cred.user!.uid}')
          .set({
        'email': _email.text.trim(),
        'name': _name.text.trim(),
      });

      await WalletService().initWallet();

      if (mounted) Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()));

    } on FirebaseAuthException catch (e) {
      String msg;
      switch (e.code) {
        case 'email-already-in-use':
          msg = 'Email đã được đăng ký!';
          break;
        case 'weak-password':
          msg = 'Mật khẩu tối thiểu 6 ký tự';
          break;
        default:
          msg = e.message ?? 'Lỗi đăng ký';
      }
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: primary,
          title: const Text('Đăng ký', style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 20),
          _field(_name, 'Họ tên', Icons.person_outline),
          const SizedBox(height: 16),
          _field(_email, 'Email', Icons.email_outlined),
          const SizedBox(height: 16),
          TextField(controller: _pass, obscureText: true,
              decoration: InputDecoration(hintText: 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline, color: Colors.grey),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 24),
          SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _register,
                style: ElevatedButton.styleFrom(backgroundColor: primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Tạo tài khoản',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              )),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, IconData icon) =>
      TextField(controller: c,
          decoration: InputDecoration(hintText: hint,
              prefixIcon: Icon(icon, color: Colors.grey),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))));
}