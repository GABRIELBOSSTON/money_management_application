import 'package:flutter/material.dart';
import 'package:hello_gabe/page/finance_home_page.dart';
import 'package:hello_gabe/page/budgets_page.dart';
import 'package:hello_gabe/page/stats_page.dart';
import 'package:hello_gabe/page/ai_page.dart';
import 'package:hello_gabe/page/profile_page.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int currentIndex = 0;

  // Key untuk akses FinanceHomePage agar bisa panggil fungsi showAddTransactionSheet
  final GlobalKey<FinanceHomePageState> financeKey =
      GlobalKey<FinanceHomePageState>();

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      FinanceHomePage(key: financeKey), // Index 0 (Home)
      const BudgetsPage(), // Index 1
      const StatsPage(), // Index 2
      const AIPage(), // Index 3
      const ProfilePage(), // Index 4 (Halaman ini ada tapi tidak ada tombolnya di menu bawah sekarang)
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack menjaga state halaman agar tidak reload saat pindah tab
      body: IndexedStack(index: currentIndex, children: pages),

      // FAB hanya muncul di Home (0) dan Budgets (1)
      floatingActionButton: currentIndex == 0 || currentIndex == 1
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF189E90),
              shape: const CircleBorder(), // Membuat FAB bulat sempurna
              onPressed: () {
                // Memanggil fungsi showAddTransactionSheet milik FinanceHomePage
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
              // 1. AI
              _navItem(
                Icons.smart_toy_outlined,
                "AI",
                currentIndex == 3,
                () => setState(() => currentIndex = 3),
              ),

              // 2. Budgets
              _navItem(
                Icons.pie_chart_outline,
                "Budgets",
                currentIndex == 1,
                () => setState(() => currentIndex = 1),
              ),

              const SizedBox(width: 40), // Spasi untuk Floating Action Button
              // 3. Stats
              _navItem(
                Icons.bar_chart,
                "Stats",
                currentIndex == 2,
                () => setState(() => currentIndex = 2),
              ),

              // 4. HOME (Dulu Profile)
              _navItem(
                Icons.home_rounded, // Icon Rumah
                "Home", // Label Home
                currentIndex == 0, // Aktif jika index 0
                () => setState(
                  () => currentIndex = 0,
                ), // Pindah ke index 0 (FinanceHomePage)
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
