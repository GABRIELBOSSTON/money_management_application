import 'package:flutter/material.dart';
import 'package:hello_gabe/page/login.dart';
import 'package:hello_gabe/main_wrapper.dart'; // wrapper untuk bottom nav persistent

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hello Gabe - Personal Finance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'Poppins'),
      home: const LoginPage(),
    );
  }
}
