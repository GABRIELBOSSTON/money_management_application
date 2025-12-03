import 'package:flutter/material.dart';

class BillPage extends StatelessWidget {
  const BillPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pay Bills"),
        backgroundColor: const Color(0xFF189E90),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text("Bill Payment Page", style: TextStyle(fontSize: 24)),
      ),
    );
  }
}
