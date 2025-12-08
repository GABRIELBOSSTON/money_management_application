import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BudgetsPage extends StatefulWidget {
  const BudgetsPage({super.key});

  @override
  State<BudgetsPage> createState() => _BudgetsPageState();
}

class _BudgetsPageState extends State<BudgetsPage> {
  DateTime _selectedDate = DateTime.now();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _user = FirebaseAuth.instance.currentUser;

  // Cache untuk data
  Map<String, double> _spendingByCategory = {};

  // Stream Subscription
  StreamSubscription<QuerySnapshot>? _spendingSubscription;

  @override
  void initState() {
    super.initState();
    _setupSpendingStream();
  }

  @override
  void dispose() {
    _spendingSubscription?.cancel();
    super.dispose();
  }

  // Mengubah bulan yang dipilih
  void _changeMonth(int monthsToAdd) {
    setState(() {
      _selectedDate =
          DateTime(_selectedDate.year, _selectedDate.month + monthsToAdd);
    });
    // Setup ulang stream untuk bulan yang baru dipilih
    _setupSpendingStream();
  }

  // Setup Stream untuk mendengarkan transaksi bulan ini secara Real-Time
  void _setupSpendingStream() {
    if (_user == null) return;

    _spendingSubscription?.cancel();

    // Format tanggal awal dan akhir bulan (yyyy-MM-dd)
    final startOfMonthStr = DateFormat('yyyy-MM-01').format(_selectedDate);
    final lastDay = DateTime(_selectedDate.year, _selectedDate.month + 1, 0);
    final endOfMonthStr = DateFormat('yyyy-MM-dd').format(lastDay);

    debugPrint("Fetching data from $startOfMonthStr to $endOfMonthStr");

    // PERBAIKAN: Hapus .where('type', isEqualTo: 'expense') dari query
    // untuk menghindari masalah "Index Required" di Firebase.
    // Kita akan filter manual di dalam loop (client-side).
    final query = _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('transactions')
        .where('date', isGreaterThanOrEqualTo: startOfMonthStr)
        .where('date', isLessThanOrEqualTo: endOfMonthStr);

    _spendingSubscription = query.snapshots().listen((snapshot) {
      Map<String, double> tempSpending = {};

      debugPrint("Found ${snapshot.docs.length} transactions in range.");

      for (var doc in snapshot.docs) {
        final data = doc.data();

        // 1. Filter Expense di sini
        if (data['type'] != 'expense') continue;

        String category = data['category'] as String? ?? 'Other';
        final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;

        // 2. Normalisasi Kategori (Agar sinkron dengan FinanceHomePage)
        // Pastikan nama di sini cocok dengan nama Budget yang Anda buat
        switch (category) {
          case 'Food & Drink':
          case 'Coffee':
            category = 'Food';
            break;
          case 'Groceries':
            category = 'Shopping';
            break;
          case 'Bill':
          case 'Housing': // Asumsi Housing masuk ke tagihan
            category = 'Bills';
            break;
          case 'Entertainment':
          case 'Travel': // Asumsi Travel masuk ke hiburan/fun
            category = 'Fun';
            break;
        }

        // Jumlahkan pengeluaran per kategori
        tempSpending[category] = (tempSpending[category] ?? 0) + amount;
      }

      // Update UI
      if (mounted) {
        setState(() {
          _spendingByCategory = tempSpending;
        });
      }
    }, onError: (e) {
      debugPrint("Error listening to spending: $e");
    });
  }

  // Menambah Budget Baru
  Future<void> _addNewBudget(String name, String category, double limit) async {
    if (_user == null) return;
    await _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('budgets')
        .add({
      'name': name,
      'category': category,
      'limit': limit,
      'createdAt': FieldValue.serverTimestamp(),
      'icon': _getIconForCategory(category),
    });
  }

  // Menambah Transaksi Cepat (Quick Add)
  Future<void> _addQuickTransaction(
      String title, String category, double amount) async {
    if (_user == null) return;

    String dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    await _firestore
        .collection('users')
        .doc(_user!.uid)
        .collection('transactions')
        .add({
      'title': title,
      'amount': amount,
      'category': category,
      'type': 'expense',
      'payment': 'Cash',
      'date': dateStr,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Transaksi berhasil dicatat!")),
      );
    }
  }

  // Helper Icon
  String _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'food':
      case 'food & drink':
      case 'coffee':
        return '🍔';
      case 'transport':
        return '🚗';
      case 'shopping':
      case 'groceries':
        return '🛒';
      case 'entertainment':
      case 'fun':
      case 'travel':
        return '🎮';
      case 'bills':
      case 'bill':
      case 'housing':
        return '💡';
      case 'school':
        return '🎓';
      case 'health':
        return '🏥';
      default:
        return '💰';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .doc(_user?.uid)
                    .collection('budgets')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError)
                    return const Center(child: Text("Error loading budgets"));
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());

                  final budgetsDocs = snapshot.data!.docs;

                  if (budgetsDocs.isEmpty) {
                    return _buildEmptyState();
                  }

                  double totalLimit = 0;
                  double totalSpent = 0;
                  List<Widget> budgetCards = [];
                  List<String> warnings = [];

                  for (var doc in budgetsDocs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final category = data['category'] ?? 'Other';
                    final limit = (data['limit'] as num?)?.toDouble() ?? 0.0;

                    // Ambil data pengeluaran real-time dari map
                    final spent = _spendingByCategory[category] ?? 0.0;

                    totalLimit += limit;
                    totalSpent += spent;

                    if (limit > 0 && (spent / limit) > 0.9 && spent <= limit) {
                      warnings.add(
                          "⚠️ Budget $category hampir habis! (${(spent / limit * 100).toInt()}%)");
                    } else if (limit > 0 && spent > limit) {
                      warnings.add("🚨 Budget $category over budget!");
                    }

                    budgetCards
                        .add(_buildBudgetCard(data, doc.id, spent, limit));
                  }

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildSummaryCircle(totalSpent, totalLimit),
                      const SizedBox(height: 20),
                      if (warnings.isNotEmpty) _buildSmartInsights(warnings),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Categories",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          TextButton.icon(
                            onPressed: () => _showAddBudgetDialog(context),
                            icon:
                                const Icon(Icons.add_circle_outline, size: 16),
                            label: const Text("New Budget"),
                          )
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...budgetCards,
                      const SizedBox(height: 80),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF189E90),
        onPressed: () => _showQuickAddDialog(context),
        icon: const Icon(Icons.flash_on, color: Colors.white),
        label: const Text("Quick Spend", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Column(
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_selectedDate),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Monthly Budget",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCircle(double spent, double limit) {
    double percentage = limit > 0 ? spent / limit : 0;
    Color progressColor =
        percentage > 1.0 ? Colors.red : const Color(0xFF189E90);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: percentage > 1 ? 1 : percentage,
                  strokeWidth: 10,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation(progressColor),
                ),
                Center(
                  child: Text(
                    "${(percentage * 100).toInt()}%",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: progressColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Spending",
                    style: TextStyle(color: Colors.grey)),
                Text(
                  "Rp ${NumberFormat('#,###').format(spent)}",
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(
                  "of Rp ${NumberFormat('#,###').format(limit)} limit",
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: percentage > 1
                        ? Colors.red.shade50
                        : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    percentage > 1
                        ? "Over: Rp ${NumberFormat('#,###').format(spent - limit)}"
                        : "Sisa: Rp ${NumberFormat('#,###').format(limit - spent)}",
                    style: TextStyle(
                        color: percentage > 1
                            ? Colors.red.shade800
                            : Colors.blue.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 12),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartInsights(List<String> warnings) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5), // Orange muda
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.orange, size: 20),
              SizedBox(width: 8),
              Text("Smart Insights",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.orange)),
            ],
          ),
          const SizedBox(height: 10),
          ...warnings.map((w) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(w,
                    style:
                        const TextStyle(fontSize: 13, color: Colors.black87)),
              )),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(
      Map<String, dynamic> data, String id, double spent, double limit) {
    double percent = limit > 0 ? spent / limit : 0;
    Color barColor = percent > 1.0
        ? Colors.red
        : (percent > 0.8 ? Colors.orange : const Color(0xFF189E90));

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5)
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10)),
                child: Text(data['icon'] ?? '💰',
                    style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['name'],
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(data['category'],
                        style:
                            const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Rp ${NumberFormat.compact().format(spent)}",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("/ ${NumberFormat.compact().format(limit)}",
                      style: const TextStyle(color: Colors.grey, fontSize: 11)),
                ],
              )
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: percent > 1 ? 1 : percent,
              minHeight: 8,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined,
              size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("Belum ada anggaran",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => _showAddBudgetDialog(context),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF189E90)),
            child: const Text("Buat Anggaran Pertama",
                style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  // DIALOGS

  void _showAddBudgetDialog(BuildContext context) {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    String selectedCategory = 'Food';
    final categories = [
      'Food',
      'Transport',
      'Shopping',
      'Fun',
      'Bills',
      'School',
      'Health',
      'Other'
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("New Budget Plan",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Budget Name",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => selectedCategory = val!,
                decoration: InputDecoration(
                  labelText: "Category",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Limit Amount (Rp)",
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF189E90),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                  onPressed: () {
                    if (nameController.text.isNotEmpty &&
                        amountController.text.isNotEmpty) {
                      _addNewBudget(nameController.text, selectedCategory,
                          double.tryParse(amountController.text) ?? 0);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Save Budget",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showQuickAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String selectedCategory = 'Food';
    final categories = [
      'Food',
      'Transport',
      'Shopping',
      'Fun',
      'Bills',
      'Other'
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("⚡ Quick Spend"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                    labelText: "What for?", hintText: "e.g. Lunch"),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: "Amount (Rp)", prefixText: "Rp "),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => selectedCategory = val!,
                decoration: const InputDecoration(labelText: "Category"),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF189E90)),
              onPressed: () {
                if (amountController.text.isNotEmpty) {
                  _addQuickTransaction(
                    titleController.text.isEmpty
                        ? "Quick Spend"
                        : titleController.text,
                    selectedCategory,
                    double.tryParse(amountController.text) ?? 0,
                  );
                  Navigator.pop(context);
                }
              },
              child:
                  const Text("Record", style: TextStyle(color: Colors.white)),
            )
          ],
        );
      },
    );
  }
}
