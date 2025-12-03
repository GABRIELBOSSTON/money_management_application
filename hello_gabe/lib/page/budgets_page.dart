import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:hello_gabe/page/finance_home_page.dart'; // untuk AddTransactionSheet

class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();

    List<String> months = [];
    for (int i = -5; i <= 6; i++) {
      DateTime m = DateTime(now.year, now.month + i);
      months.add(DateFormat('MMM yyyy').format(m));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 20),
              child: Text(
                "Budgets",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 15),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: months.map((month) {
                  bool active = month == DateFormat('MMM yyyy').format(now);
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? const Color(0xFF189e90)
                          : const Color(0xFFE6E6E6),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      month,
                      style: TextStyle(
                        color: active ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Rp 1.775.000 Left",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const Text(
              "26 days remaining • 3 categories",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 60,
                      startDegreeOffset: -90,
                      sections: [
                        PieChartSectionData(
                          value: 24,
                          color: const Color(0xFF189e90),
                          radius: 18,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: 76,
                          color: Colors.grey[200],
                          radius: 18,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
                  const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "24%",
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF189e90),
                        ),
                      ),
                      Text(
                        "Spent so far",
                        style: TextStyle(color: Colors.grey),
                      ),
                      Text(
                        "☐ Oct 5, 2025",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 100),
                  children: const [
                    _BudgetItem(
                      icon: "🍽️",
                      name: "Food & Drink",
                      trans: "5 transactions",
                      spent: 55,
                      limit: 800,
                      percent: 7,
                    ),
                    _BudgetItem(
                      icon: "🚌",
                      name: "Transport",
                      trans: "2 transactions",
                      spent: 20,
                      limit: 350,
                      percent: 6,
                    ),
                    _BudgetItem(
                      icon: "📜",
                      name: "Bills & Fees",
                      trans: "2 transactions",
                      spent: 500,
                      limit: 1200,
                      percent: 42,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF189e90),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const AddTransactionSheet(),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      // BOTTOM NAV DIHAPUS — SUDAH ADA DI MAINWRAPPER
    );
  }
}

class _BudgetItem extends StatelessWidget {
  final String icon;
  final String name;
  final String trans;
  final double spent;
  final double limit;
  final double percent;

  const _BudgetItem({
    required this.icon,
    required this.name,
    required this.trans,
    required this.spent,
    required this.limit,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  trans,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percent / 100,
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFF189e90),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            "Rp ${spent.toInt()}k / ${limit.toInt()}k",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
