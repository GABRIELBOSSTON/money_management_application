import 'package:flutter/material.dart';
import 'package:hello_gabe/page/finance_home_page.dart';
import 'package:hello_gabe/page/budgets_page.dart' as budget;
import 'package:hello_gabe/page/stats_page.dart' as stats;
import 'package:hello_gabe/page/ai_page.dart';
import 'package:hello_gabe/page/profile_page.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int currentIndex = 0;

  final GlobalKey<FinanceHomePageState> financeKey =
      GlobalKey<FinanceHomePageState>();

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      FinanceHomePage(key: financeKey),
      const budget.BudgetsPage(),
      const stats.StatsPage(),
      const AIPage(),
      const ProfilePage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentIndex, children: pages),
      floatingActionButton: currentIndex == 0 || currentIndex == 1
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF189E90),
              shape: const CircleBorder(),
              onPressed: () {
                financeKey.currentState?.showAddTransactionSheet();
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        elevation: 10,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(
                Icons.smart_toy_outlined,
                "AI",
                currentIndex == 3,
                () => setState(() => currentIndex = 3),
              ),
              _navItem(
                Icons.pie_chart_outline,
                "Budgets",
                currentIndex == 1,
                () => setState(() => currentIndex = 1),
              ),
              const SizedBox(width: 40),
              _navItem(
                Icons.bar_chart,
                "Stats",
                currentIndex == 2,
                () => setState(() => currentIndex = 2),
              ),
              _navItem(
                Icons.home_rounded,
                "Home",
                currentIndex == 0,
                () => setState(() => currentIndex = 0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF189E90) : Colors.grey[400],
              size: 26,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive ? const Color(0xFF189E90) : Colors.grey[400],
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
