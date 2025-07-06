import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
// make sure this file exists

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home:
          LoginScreen(), //LoginPage //  UserLogin  this points to your user_login.dart
    );
  }
}
