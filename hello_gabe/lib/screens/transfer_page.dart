import 'package:flutter/material.dart';

class TransferPage extends StatelessWidget {
  const TransferPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Transfer"),
        backgroundColor: const Color(0xFF189E90),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text("Transfer Page", style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
