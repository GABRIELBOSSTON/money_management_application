import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  // Warna-warna
  final Color primaryColor = const Color(0xFF189E90);
  final Color bgColor = const Color(0xFFF4F7F6);

  // Kategori & Warna (Disamakan dengan Home Page)
  final Map<String, Color> categoryColors = {
    'Food': Color(0xFFFF9F43),
    'Food & Drink': Color(0xFFFF9F43),
    'Transport': Color(0xFFFF6B6B),
    'Shopping': Color(0xFF2ECCC7),
    'Groceries': Color(0xFF2ECCC7),
    'Bills': Color(0xFF5F27CD),
    'Bill': Color(0xFF5F27CD),
    'Housing': Color(0xFF54A0FF),
    'Fun': Color(0xFFFF9FF3),
    'Entertainment': Color(0xFFFF9FF3),
    'Travel': Color(0xFF00D2D3),
    'Salary': Color(0xFF1DD1A1),
    'Other': Color(0xFFA5B1C2),
  };

  // Stream Query yang SAMA PERSIS dengan Home Page
  Stream<QuerySnapshot> _getTransactionsStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .orderBy('date',
              descending: true) // Hanya urutkan, jangan filter dulu
          .snapshots();
    }
    return const Stream.empty();
  }

  // Helper Format Rupiah
  String formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Statistics Analysis",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getTransactionsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // --- PROSES DATA DI SINI (MEMORY) ---
          // Ini menjamin data pasti terbaca jika di Home Page ada

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("Belum ada data transaksi."));
          }

          double totalIncome = 0;
          double totalExpense = 0;
          Map<String, double> categoryMap = {};

          // Kita filter data bulan ini saja secara manual
          String currentMonth = DateFormat('yyyy-MM').format(DateTime.now());

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            // 1. Ambil Tanggal
            String dateStr = data['date'] ?? '';
            // Jika tanggal tidak mengandung bulan ini, skip (opsional, bisa dihapus jika mau All Time)
            if (!dateStr.startsWith(currentMonth)) continue;

            // 2. Ambil Amount (Aman dari String/Int/Double)
            double amount = 0;
            var rawAmount = data['amount'];
            if (rawAmount is num) {
              amount = rawAmount.toDouble();
            } else if (rawAmount is String) {
              String clean = rawAmount.replaceAll(RegExp(r'[^0-9]'), '');
              amount = double.tryParse(clean) ?? 0;
            }

            // 3. Cek Tipe
            String type = (data['type'] ?? '').toString().toLowerCase();
            String category = data['category'] ?? 'Other';

            if (type == 'income') {
              totalIncome += amount;
            } else if (type == 'expense') {
              totalExpense += amount;
              // Grouping Category
              categoryMap[category] = (categoryMap[category] ?? 0) + amount;
            }
          }

          // Hitung Sisa Saldo Bulan Ini
          double balance = totalIncome - totalExpense;

          // Siapkan data grafik
          List<Map<String, dynamic>> chartData = categoryMap.entries.map((e) {
            return {
              'name': e.key,
              'amount': e.value,
              'percent':
                  totalExpense > 0 ? (e.value / totalExpense) * 100 : 0.0,
              'color': categoryColors[e.key] ?? Colors.grey,
            };
          }).toList();

          // Urutkan dari terbesar
          chartData.sort((a, b) =>
              (b['amount'] as double).compareTo(a['amount'] as double));

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. KARTU SALDO BULAN INI
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Color(0xFF0F9B8E), primaryColor]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: primaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: Offset(0, 5))
                    ],
                  ),
                  child: Column(
                    children: [
                      Text("Balance (Bulan Ini)",
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 5),
                      Text(formatCurrency(balance),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatItem("Income", totalIncome,
                              Icons.arrow_downward, Colors.greenAccent),
                          Container(
                              width: 1, height: 40, color: Colors.white24),
                          _buildStatItem("Expense", totalExpense,
                              Icons.arrow_upward, Colors.redAccent),
                        ],
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 2. GRAFIK PIE (PENGELUARAN)
                const Text("Pengeluaran per Kategori",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                if (totalExpense > 0)
                  Row(
                    children: [
                      // Grafik Kiri
                      SizedBox(
                        height: 150,
                        width: 150,
                        child: CustomPaint(
                          painter: SimplePieChartPainter(
                              data: chartData, total: totalExpense),
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Legend Kanan
                      Expanded(
                        child: Column(
                          children: chartData
                              .take(4)
                              .map((d) => _buildLegend(d))
                              .toList(),
                        ),
                      )
                    ],
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10)),
                    child: const Center(
                        child: Text("Belum ada pengeluaran bulan ini",
                            style: TextStyle(color: Colors.grey))),
                  ),

                const SizedBox(height: 30),

                // 3. DETAIL LIST
                const Text("Detail Kategori",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...chartData.map((d) => _buildDetailItem(d)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, double val, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration:
              BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            Text(NumberFormat.compact(locale: 'id_ID').format(val),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  Widget _buildLegend(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CircleAvatar(radius: 5, backgroundColor: data['color']),
          const SizedBox(width: 8),
          Expanded(
              child: Text(data['name'], style: const TextStyle(fontSize: 12))),
          Text("${(data['percent'] as double).toStringAsFixed(1)}%",
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildDetailItem(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5)
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: (data['color'] as Color).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.category, color: data['color']),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['name'],
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: (data['percent'] as double) / 100,
                  backgroundColor: Colors.grey[100],
                  valueColor: AlwaysStoppedAnimation(data['color']),
                  minHeight: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(formatCurrency(data['amount']),
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }
}

// Painter Sederhana agar tidak error matematika
class SimplePieChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final double total;

  SimplePieChartPainter({required this.data, required this.total});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;

    // Paint Background (jika kosong)
    final bgPaint = Paint()
      ..color = Colors.grey[200]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20;
    canvas.drawCircle(center, radius - 10, bgPaint);

    if (total <= 0) return;

    for (var item in data) {
      double sweepAngle = (item['amount'] / total) * 2 * math.pi;

      final paint = Paint()
        ..color = item['color']
        ..style = PaintingStyle.stroke
        ..strokeWidth = 25
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(rect.deflate(12.5), startAngle, sweepAngle, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
