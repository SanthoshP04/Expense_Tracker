import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application_1/models/expense_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box<ExpenseModel>('expenses');

  List<ExpenseModel> get expenses => box.values.toList();

  final double totalBudget = 5000.0;

  double get totalExpenses =>
      expenses.fold(0.0, (sum, item) => sum + item.amount);

  double get balance => totalBudget - totalExpenses;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f2f2),

      appBar: AppBar(
        title: const Text("Expense Tracker"),
        backgroundColor: Colors.black,
        foregroundColor: const Color.fromARGB(255, 255, 253, 253),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newExpense =
              await Navigator.pushNamed(context, "/add-expense")
                  as ExpenseModel?;

          if (newExpense != null) {
            await box.add(newExpense);
            setState(() {});
          }
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, size: 30),
        backgroundColor: const Color.fromARGB(255, 4, 4, 4),
        foregroundColor: const Color.fromARGB(255, 255, 255, 255),
      ),

      body: Column(
        children: [
          // TOP SUMMARY SECTION
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black, Colors.black87],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Monthly Overview",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),

                const SizedBox(height: 8),

                Text(
                  "₹${totalBudget.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _summaryTile(
                      "Expenses",
                      "₹${totalExpenses.toStringAsFixed(2)}",
                      Colors.red,
                    ),
                    _summaryTile(
                      "Balance",
                      "₹${balance.toStringAsFixed(2)}",
                      Colors.green,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Expense LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 5),
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final e = expenses[index];
                return ExpenseCard(
                  title: e.title,
                  amount: e.amount,
                  date: e.date,
                  index: index,
                  onDelete: () => setState(() {}),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------
  // SUMMARY TILE FIXED COLOR VERSION
  // --------------------------------------------
  Widget _summaryTile(String title, String value, Color indicatorColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),

        const SizedBox(height: 4),

        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: indicatorColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),

            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ----------------------------------------------------
//        ✨ EXPENSE CARD WITH FIXED COLORS
// ----------------------------------------------------

class ExpenseCard extends StatelessWidget {
  final String title;
  final DateTime date;
  final double amount;
  final int index;
  final VoidCallback onDelete;

  const ExpenseCard({
    super.key,
    required this.title,
    required this.date,
    required this.amount,
    required this.index,
    required this.onDelete,
  });

  String get formattedDate => DateFormat("MMM dd, yyyy").format(date);

  void confirmDelete(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Expense"),
          content: const Text("Are you sure you want to delete this expense?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Hive.box<ExpenseModel>('expenses').deleteAt(index);
                Navigator.pop(context);
                onDelete();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Expense deleted"),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(2, 4)),
        ],
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // LEFT SIDE
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.length > 12 ? "${title.substring(0, 12)}..." : title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black, // FIXED
                ),
              ),

              const SizedBox(height: 5),

              Text(
                formattedDate,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black54, // FIXED
                ),
              ),
            ],
          ),

          // AMOUNT BOX
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "₹${amount.toStringAsFixed(2)}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // DELETE BUTTON
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => confirmDelete(context, index),
          ),
        ],
      ),
    );
  }
}
