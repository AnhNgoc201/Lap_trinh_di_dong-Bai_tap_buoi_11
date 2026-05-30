import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  bool _sent = false;

  Future<void> _send() async {
    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: _email.text.trim());
      setState(() => _sent = true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF6C5CE7);
    return Scaffold(
      appBar: AppBar(backgroundColor: primary,
          title: const Text('Quên mật khẩu',
              style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent
            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.mark_email_read, size: 80, color: primary),
          const SizedBox(height: 16),
          const Text('Email đặt lại mật khẩu đã được gửi!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18)),
        ])
            : Column(children: [
          const SizedBox(height: 40),
          const Text('Nhập email để nhận link đặt lại mật khẩu',
              style: TextStyle(fontSize: 16)),
          const SizedBox(height: 24),
          TextField(
            controller: _email,
            decoration: InputDecoration(hintText: 'Email',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12))),
          ),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity,
              child: ElevatedButton(onPressed: _send,
                  style: ElevatedButton.styleFrom(backgroundColor: primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                  child: const Text('Gửi email',
                      style: TextStyle(color: Colors.white, fontSize: 16)))),
        ]),
      ),
    );
  }
}