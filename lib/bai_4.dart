import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart'; // thêm dòng này
import 'package:flutter/material.dart';
import 'screens/auth/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Thêm dòng này
  FirebaseDatabase.instance.databaseURL =
  'https://phamanhngoc-ltdd-chuong5-3458e-default-rtdb.asia-southeast1.firebasedatabase.app';

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'zhippay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6C5CE7)),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}