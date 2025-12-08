import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hello_gabe/firebase_options.dart';
import 'package:hello_gabe/page/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hello Gabe Finance',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Inter', // Jika pakai font custom
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
