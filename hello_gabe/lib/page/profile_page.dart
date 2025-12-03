import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: const Color(0xFF189E90),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFF189E90),
              child: Text(
                "G",
                style: TextStyle(fontSize: 40, color: Colors.white),
              ),
            ),
            SizedBox(height: 20),
            Text(
              "Hello, Gabriel!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text("gabriel@example.com", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
