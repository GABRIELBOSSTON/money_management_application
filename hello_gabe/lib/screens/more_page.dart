import 'package:flutter/material.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("More"),
        backgroundColor: const Color(0xFF189E90),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text("More Features", style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
