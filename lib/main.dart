import 'package:flutter/material.dart';

void main() {
  runApp(const MasroufiApp());
}

class MasroufiApp extends StatelessWidget {
  const MasroufiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مصروفي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1110),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF2E9E7F),
          surface: Color(0xFF151E1B),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class CategoryItem {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

class ExpenseRecord {
  final String id;
  final String categoryId;
  final double amount;
  final String note;
  final DateTime date;

  ExpenseRecord({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.note,
    required this.date,
  });
}

class DebtRecord {
  final String id;
  final String person;
  final double amount;
  final bool isOwedToMe; // true = ديون لي، false = ديون عليّ
  final String note;
  bool isPaid;

  DebtRecord({
    required this.id,
    required this.person,
    required this.amount,
    required this.isOwedToMe,
    required this.note,
    this.isPaid = false,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color bgDark = Color(0xFF0E1110);
  static const Color cardDark = Color(0xFF151E1B);
  static const Color accent = Color(0xFF2E9E7F);

  final List<ExpenseRecord> _expenses = [];

  double get _monthlyTotal {
    final now = DateTime.now();
    return _expenses
        .where((expense) =>
            expense.date.year == now.year && expense.date.month == now.month)
        .fold<double>(0, (total, expense) => total + expense.amount);
  }

  Future<void> _showAddExpenseDialog() async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String? validationMessage;

    final expense = await showDialog<ExpenseRecord>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: cardDark,
          title: const Text('إضافة مصروف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'ر.س',
                ),
              ),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'),
              ),
              if (validationMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  validationMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(
                  amountController.text.trim().replaceAll(',', '.'),
                );
                if (amount == null || amount <= 0) {
                  setDialogState(
                    () => validationMessage = 'أدخل مبلغًا صحيحًا أكبر من صفر',
                  );
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  ExpenseRecord(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    categoryId: 'other',
                    amount: amount,
                    note: noteController.text.trim(),
                    date: DateTime.now(),
                  ),
                );
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );

    amountController.dispose();
    noteController.dispose();

    if (expense != null && mounted) {
      setState(() => _expenses.insert(0, expense));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        title: const Text('مصروفي'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              color: cardDark,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مصروفات هذا الشهر',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${_monthlyTotal.toStringAsFixed(2)} ر.س',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text('عدد المصروفات: ${_expenses.length}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'آخر المصروفات',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (_expenses.isEmpty)
              Card(
                color: cardDark,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28, horizontal: 20),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long, size: 40, color: accent),
                      SizedBox(height: 12),
                      Text('لا توجد مصروفات بعد'),
                      SizedBox(height: 4),
                      Text(
                        'اضغط على زر الإضافة لتسجيل أول مصروف',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._expenses.map(
                (expense) => Card(
                  color: cardDark,
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: accent,
                      child: Icon(Icons.shopping_bag, color: Colors.white),
                    ),
                    title: Text(
                      expense.note.isEmpty ? 'مصروف' : expense.note,
                    ),
                    subtitle: Text(
                      '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                    ),
                    trailing: Text('${expense.amount.toStringAsFixed(2)} ر.س'),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddExpenseDialog,
        backgroundColor: accent,
        icon: const Icon(Icons.add),
        label: const Text('إضافة مصروف'),
      ),
    );
  }
}
