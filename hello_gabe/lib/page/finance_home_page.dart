import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hello_gabe/page/settings_page.dart'; // Pastikan import ini benar sesuai struktur folder Anda

class FinanceHomePage extends StatefulWidget {
  const FinanceHomePage({super.key});

  @override
  State<FinanceHomePage> createState() => FinanceHomePageState();
}

class FinanceHomePageState extends State<FinanceHomePage> {
  DateTime now = DateTime.now();
  bool balanceVisible = true;
  String selectedFilter = "All";

  final Color primaryColor = const Color(0xFF189E90);

  // PERBAIKAN: Menambahkan kategori agar sesuai dengan pilihan di AddTransactionSheet
  final Map<String, Map<String, dynamic>> categories = {
    // Expense
    "Food": {"icon": "🍔", "color": const Color(0xFFFFF3E0)},
    "Food & Drink": {"icon": "🍽️", "color": const Color(0xFFFFF3E0)},
    "Transport": {"icon": "🚗", "color": const Color(0xFFFFEBEE)},
    "Shopping": {"icon": "🛒", "color": const Color(0xFFE0F7FA)},
    "Housing": {"icon": "🏠", "color": const Color(0xFFE8F5E9)},
    "Bills": {"icon": "💡", "color": const Color(0xFFF3E5F5)},
    "Bill": {"icon": "🧾", "color": const Color(0xFFF3E5F5)},
    "School": {"icon": "🎓", "color": const Color(0xFFE3F2FD)},
    "Health": {"icon": "🏥", "color": const Color(0xFFFFEBEE)},
    "Fun": {"icon": "🎮", "color": const Color(0xFFFCE4EC)},
    "Travel": {"icon": "✈️", "color": const Color(0xFFE0F2F1)},
    "Coffee": {"icon": "☕", "color": const Color(0xFFEFEBE9)},
    "Groceries": {"icon": "🛒", "color": const Color(0xFFE0F7FA)},

    // Income
    "Salary": {"icon": "💼", "color": const Color(0xFFE8F5E8)},
    "Extra": {"icon": "💰", "color": const Color(0xFFFFFDE7)},
    "Invest": {"icon": "📈", "color": const Color(0xFFE1F5FE)},
    "Gift": {"icon": "🎁", "color": const Color(0xFFFCE4EC)},
  };

  String formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  void showAddTransactionSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTransactionSheet(),
    ).then((newTransaction) async {
      if (newTransaction != null) {
        await _addTransactionToFirestore(newTransaction);
      }
    });
  }

  Future<void> _addTransactionToFirestore(
    Map<String, dynamic> transaction,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .add(transaction);
    }
  }

  Stream<QuerySnapshot> _getTransactionsStream() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Query query = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('transactions')
          .orderBy('date', descending: true);

      // Filter logic (Client side filtering is easier for small data,
      // but for strict backend filtering you'd need composite indexes in Firestore)
      return query.snapshots();
    }
    return const Stream.empty();
  }

  @override
  Widget build(BuildContext context) {
    List<String> months = [];
    for (int i = -6; i <= 6; i++) {
      DateTime m = DateTime(now.year, now.month + i);
      months.add(DateFormat('MMM yyyy').format(m));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getTransactionsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading transactions'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<Map<String, dynamic>> transactions = snapshot.data!.docs.map((
            doc,
          ) {
            return doc.data() as Map<String, dynamic>;
          }).toList();

          // Client-side filtering based on dropdown
          if (selectedFilter == "Income") {
            transactions =
                transactions.where((t) => t['type'] == 'income').toList();
          } else if (selectedFilter == "Expense") {
            transactions =
                transactions.where((t) => t['type'] == 'expense').toList();
          }
          // Note: "Today", "This Week" logic requires date parsing which is heavier here,
          // usually better handled by Query but kept simple for fix.

          double income = transactions
              .where((t) => t['type'] == "income")
              .fold(0.0, (sum, t) => sum + (t['amount'] as num).toDouble());

          double expense = transactions
              .where((t) => t['type'] == "expense")
              .fold(0.0, (sum, t) => sum + (t['amount'] as num).toDouble());

          double balance = income - expense;

          Map<String, List<Map<String, dynamic>>> grouped = {};
          for (var t in transactions) {
            grouped.putIfAbsent(t['date'] as String, () => []).add(t);
          }

          return SafeArea(
            child: Column(
              children: [
                // HEADER
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 5, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsPage(),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Hello, User!",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 11,
                              ),
                            ),
                            const Text(
                              "Welcome back!",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          "Done",
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 5),

                // MONTH SCROLLER
                SizedBox(
                  height: 30,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: months.length,
                    itemBuilder: (context, index) {
                      String month = months[index];
                      bool active = month == DateFormat('MMM yyyy').format(now);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 0,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? primaryColor : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: active
                              ? null
                              : Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          month,
                          style: TextStyle(
                            color: active ? Colors.white : Colors.grey[700],
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // BALANCE CARD
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [const Color(0xFF0F9B8E), primaryColor],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total Balance",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(
                              () => balanceVisible = !balanceVisible,
                            ),
                            child: Icon(
                              balanceVisible
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.white70,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        balanceVisible
                            ? formatCurrency(balance)
                            : "Rp ••••••••",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _incomeExpenseBox(
                              "Income",
                              income,
                              Icons.arrow_downward_rounded,
                              Colors.lightGreenAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _incomeExpenseBox(
                              "Expense",
                              expense,
                              Icons.arrow_upward_rounded,
                              Colors.pinkAccent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // QUICK ACTIONS
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _quickAction(Icons.add_card, "Top Up",
                          showAddTransactionSheet), // Using the function here
                      _quickAction(Icons.send_rounded, "Transfer", () {}),
                      _quickAction(Icons.receipt_long, "Bill", () {}),
                      _quickAction(Icons.apps_rounded, "More", () {}),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // TRANSACTIONS HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Transactions",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: SizedBox(
                          height: 25,
                          child: DropdownButton<String>(
                            value: selectedFilter,
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              size: 16,
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black87,
                            ),
                            items: [
                              "All",
                              "Income",
                              "Expense",
                            ]
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => selectedFilter = v!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // TRANSACTION LIST
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                    itemCount: grouped.keys.length,
                    itemBuilder: (context, i) {
                      String dateKey = grouped.keys.elementAt(i);
                      DateTime date = DateTime.parse(dateKey);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 4),
                            child: Text(
                              "${date.day} ${[
                                'Mon',
                                'Tue',
                                'Wed',
                                'Thu',
                                'Fri',
                                'Sat',
                                'Sun'
                              ][date.weekday - 1]} ${date.day}/${date.month}",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ...grouped[dateKey]!.map((t) {
                            var cat = categories[t['category']] ??
                                {"icon": "❓", "color": Colors.grey[200]};
                            bool isIncome = t['type'] == "income";
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.05),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: cat['color'] as Color,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        cat['icon'] as String,
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t['category'] as String,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                        Text(
                                          t['payment'] as String,
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    "${isIncome ? '+' : '-'} ${formatCurrency(t['amount'] as double)}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      color: isIncome
                                          ? Colors.green[700]
                                          : Colors.red[600],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _incomeExpenseBox(
    String label,
    double amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.white70, fontSize: 9)),
              Text(
                formatCurrency(amount),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4),
              ],
            ),
            child: Icon(icon, color: primaryColor, size: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// DATA LIST
// ==========================================

final List<Map<String, String>> expenseCategories = [
  {"icon": "🍔", "name": "Food"},
  {"icon": "🚗", "name": "Transport"},
  {"icon": "🛒", "name": "Shopping"},
  {"icon": "🏠", "name": "Housing"},
  {"icon": "💡", "name": "Bills"},
  {"icon": "🎓", "name": "School"},
  {"icon": "🏥", "name": "Health"},
  {"icon": "🎮", "name": "Fun"},
  {"icon": "✈️", "name": "Travel"},
];

final List<Map<String, String>> incomeCategories = [
  {"icon": "💼", "name": "Salary"},
  {"icon": "💰", "name": "Extra"},
  {"icon": "📈", "name": "Invest"},
  {"icon": "🎁", "name": "Gift"},
];

// ==========================================
// ADD TRANSACTION SHEET
// ==========================================

class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key});
  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  String amount = "0";
  // PERBAIKAN: Menambahkan variabel untuk menyimpan nama kategori
  String selectedCategoryName = "Food";
  String selectedCategoryIcon = "🍔";

  String selectedAccount = "Cash";
  String note = "";
  String tab = "expense";

  void input(String value) {
    setState(() {
      if (value == "⌫") {
        amount =
            amount.length > 1 ? amount.substring(0, amount.length - 1) : "0";
      } else if (value == "=") {
        amount = amount;
      } else {
        amount = amount == "0" ? value : amount + value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFF0a0a0a),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0f9b8e), Color(0xFF189e90)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Add Transaction",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: () {
                        // PERBAIKAN: Menggunakan selectedCategoryName, bukan hardcode "Food & Drink"
                        Navigator.pop(context, {
                          "date": DateFormat(
                            'yyyy-MM-dd',
                          ).format(DateTime.now()),
                          "category":
                              selectedCategoryName, // Gunakan variabel dinamis
                          "payment": selectedAccount,
                          "amount":
                              double.tryParse(amount.replaceAll('.', '')) ?? 0,
                          "type": tab,
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => CategoryModal(
                          tab: tab,
                          onTabChanged: (newTab) =>
                              setState(() => tab = newTab),
                          // PERBAIKAN: Menerima icon DAN nama kategori
                          onSelect: (icon, name) => setState(() {
                            selectedCategoryIcon = icon;
                            selectedCategoryName = name;
                          }),
                        ),
                      ),
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            children: [
                              Text(
                                selectedCategoryIcon,
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                selectedCategoryName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_drop_down,
                                  color: Colors.white70)
                            ],
                          )),
                    ),
                    Text(
                      amount,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "IDR",
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _formTile(
                  "Account",
                  selectedAccount,
                  Icons.account_balance_wallet_outlined,
                ),
                _formTile("Today", "", Icons.calendar_today),
                _formTile(
                  "Note",
                  note,
                  Icons.note_add_outlined,
                  isInput: true,
                  onChanged: (v) => note = v,
                ),
              ],
            ),
          ),
          Container(
            color: const Color(0xFF111111),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              childAspectRatio: 1.5,
              padding: const EdgeInsets.all(8),
              children: [
                "1",
                "2",
                "3",
                "÷",
                "4",
                "5",
                "6",
                "×",
                "7",
                "8",
                "9",
                "−",
                ".",
                "0",
                "⌫",
                "+",
              ].map((k) {
                Color bg = const Color(0xFF1e1e1e);
                if (k == "÷" || k == "×" || k == "−" || k == "+")
                  bg = const Color(0xFF189e90);
                if (k == "⌫") bg = Colors.red[700]!;
                return MaterialButton(
                  color: bg,
                  onPressed: () => input(k),
                  child: Text(
                    k,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formTile(
    String title,
    String value,
    IconData icon, {
    bool isInput = false,
    Function(String)? onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.teal[400], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: isInput
                ? TextField(
                    decoration: InputDecoration(
                      hintText: title,
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    style: const TextStyle(color: Colors.white),
                    onChanged: onChanged,
                  )
                : Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
          ),
          if (value.isNotEmpty)
            Text(
              value,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
        ],
      ),
    );
  }
}

// ==========================================
// CATEGORY MODAL
// ==========================================

class CategoryModal extends StatefulWidget {
  final String tab;
  final Function(String) onTabChanged;
  // PERBAIKAN: Callback sekarang menerima (Icon, Nama)
  final Function(String, String) onSelect;

  const CategoryModal({
    super.key,
    required this.tab,
    required this.onTabChanged,
    required this.onSelect,
  });
  @override
  State<CategoryModal> createState() => _CategoryModalState();
}

class _CategoryModalState extends State<CategoryModal> {
  late String currentTab;
  @override
  void initState() {
    currentTab = widget.tab;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Color(0xFF1a1a1a),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentTab == "expense"
                          ? Colors.red[600]
                          : Colors.grey[700],
                    ),
                    onPressed: () {
                      setState(() => currentTab = "expense");
                      widget.onTabChanged("expense");
                    },
                    child: const Text(
                      "Expense",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentTab == "income"
                          ? Colors.green[600]
                          : Colors.grey[700],
                    ),
                    onPressed: () {
                      setState(() => currentTab = "income");
                      widget.onTabChanged("income");
                    },
                    child: const Text(
                      "Income",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 4,
              childAspectRatio: 1.0,
              children: (currentTab == "expense"
                      ? expenseCategories
                      : incomeCategories)
                  .map((cat) {
                return GestureDetector(
                  onTap: () {
                    // PERBAIKAN: Mengirim Icon DAN Nama Kategori kembali
                    widget.onSelect(cat["icon"]!, cat["name"]!);
                    Navigator.pop(context);
                  },
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        child: Text(
                          cat["icon"]!,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cat["name"]!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
