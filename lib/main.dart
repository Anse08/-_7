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

  static const List<CategoryItem> _categories = [
    CategoryItem(
      id: 'coffee',
      name: 'قهوة',
      icon: Icons.coffee,
      color: Color(0xFFE6A76A),
    ),
    CategoryItem(
      id: 'food',
      name: 'أكل',
      icon: Icons.restaurant,
      color: Color(0xFFE9A258),
    ),
    CategoryItem(
      id: 'transport',
      name: 'مواصلات',
      icon: Icons.directions_bus,
      color: Color(0xFF77A9E8),
    ),
    CategoryItem(
      id: 'shopping',
      name: 'تسوق',
      icon: Icons.shopping_bag_outlined,
      color: Color(0xFFE27AA8),
    ),
    CategoryItem(
      id: 'bills',
      name: 'فواتير',
      icon: Icons.receipt_long,
      color: Color(0xFFB18AE8),
    ),
    CategoryItem(
      id: 'health',
      name: 'صحة',
      icon: Icons.add,
      color: Color(0xFFE77A78),
    ),
    CategoryItem(
      id: 'fun',
      name: 'ترفيه',
      icon: Icons.sports_esports,
      color: Color(0xFFE5C94E),
    ),
    CategoryItem(
      id: 'wallet',
      name: 'رصيد',
      icon: Icons.phone_android,
      color: Color(0xFF62C7D4),
    ),
    CategoryItem(
      id: 'other',
      name: 'أخرى',
      icon: Icons.more_horiz,
      color: Color(0xFF9AA8A0),
    ),
  ];

  final List<ExpenseRecord> _expenses = [];
  final List<DebtRecord> _debts = [];
  late DateTime _selectedMonth;
  int _selectedTab = 0;
  String _selectedCategoryId = 'food';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  List<ExpenseRecord> get _monthExpenses => _expenses
      .where((expense) =>
          expense.date.year == _selectedMonth.year &&
          expense.date.month == _selectedMonth.month)
      .toList();

  double get _monthlyTotal =>
      _monthExpenses.fold<double>(0, (total, expense) => total + expense.amount);

  double get _highestExpense {
    if (_monthExpenses.isEmpty) return 0;
    return _monthExpenses
        .map((expense) => expense.amount)
        .reduce((first, second) => first > second ? first : second);
  }

  double get _dailyAverage {
    final now = DateTime.now();
    final elapsedDays = _selectedMonth.year == now.year &&
            _selectedMonth.month == now.month
        ? now.day
        : DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0).day;
    return elapsedDays == 0 ? 0 : _monthlyTotal / elapsedDays;
  }

  String get _monthTitle {
    const months = [
      'جانفي',
      'فيفري',
      'مارس',
      'أفريل',
      'ماي',
      'جوان',
      'جويلية',
      'أوت',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    return '${months[_selectedMonth.month - 1]} ${_selectedMonth.year}';
  }

  String _formatAmount(double amount) {
    final value = amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    return '$value دج';
  }

  Future<void> _showAddExpenseDialog(CategoryItem category) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String? validationMessage;

    final expense = await showDialog<ExpenseRecord>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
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
                  suffixText: 'دج',
                ),
              ),
              TextField(
                controller: noteController,
                decoration: InputDecoration(labelText: 'ملاحظة - ${category.name}'),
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
                    categoryId: category.id,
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

  Future<void> _showAddDebtDialog() async {
    final personController = TextEditingController();
    final amountController = TextEditingController();
    var isOwedToMe = true;
    String? validationMessage;

    final debt = await showDialog<DebtRecord>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: cardDark,
          title: const Text('إضافة دين'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: personController,
                decoration: const InputDecoration(labelText: 'اسم الشخص'),
              ),
              TextField(
                controller: amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'دج',
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('لي')),
                  ButtonSegment(value: false, label: Text('عليّ')),
                ],
                selected: {isOwedToMe},
                onSelectionChanged: (selection) =>
                    setDialogState(() => isOwedToMe = selection.first),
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
                if (personController.text.trim().isEmpty ||
                    amount == null ||
                    amount <= 0) {
                  setDialogState(
                    () => validationMessage = 'أدخل الاسم ومبلغًا صحيحًا',
                  );
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  DebtRecord(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    person: personController.text.trim(),
                    amount: amount,
                    isOwedToMe: isOwedToMe,
                    note: '',
                  ),
                );
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );

    personController.dispose();
    amountController.dispose();
    if (debt != null && mounted) {
      setState(() => _debts.insert(0, debt));
    }
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'مصروفي',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          'دفتر المصاريف والديون بالدينار الجزائري',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.white60),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2922),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF26372F)),
      ),
      child: Row(
        children: [
          _buildTab('المصاريف', 0),
          _buildTab('الديون', 1),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF102019) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 10,
                      offset: Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : Colors.white60,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMonthSummary() {
    final isExpenseTab = _selectedTab == 0;
    final monthDebts = _debts;
    final debtTotal = monthDebts.fold<double>(
      0,
      (total, debt) => total + (debt.isPaid ? 0 : debt.amount),
    );
    final amount = isExpenseTab ? _monthlyTotal : debtTotal;
    final count = isExpenseTab
        ? _monthExpenses.length
        : monthDebts.where((debt) => !debt.isPaid).length;
    final highest = isExpenseTab ? _highestExpense : debtTotal;
    final average =
        isExpenseTab ? _dailyAverage : (count == 0 ? 0.0 : debtTotal / count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isExpenseTab ? 'أنفقت في $_monthTitle' : 'ملخص الديون',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white70,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            _monthButton(Icons.chevron_right, () {
              setState(() {
                _selectedMonth =
                    DateTime(_selectedMonth.year, _selectedMonth.month - 1);
              });
            }),
            const SizedBox(width: 8),
            _monthButton(
              Icons.chevron_left,
              _selectedMonth.year == DateTime.now().year &&
                      _selectedMonth.month == DateTime.now().month
                  ? null
                  : () {
                      setState(() {
                        _selectedMonth = DateTime(
                          _selectedMonth.year,
                          _selectedMonth.month + 1,
                        );
                      });
                    },
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          _formatAmount(amount),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -1.3,
              ),
        ),
        const SizedBox(height: 3),
        Text(
          isExpenseTab
              ? 'اليوم: ${_formatAmount(_todayTotal)}'
              : 'ديون لي: ${_formatAmount(_unpaidDebtTotal(true))}  •  عليّ: ${_formatAmount(_unpaidDebtTotal(false))}',
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: Colors.white60),
        ),
        const SizedBox(height: 20),
        const Divider(color: Color(0xFF26332E), height: 1),
        const SizedBox(height: 14),
        Row(
          children: [
            _buildStat(
              isExpenseTab ? 'المتوسط اليومي' : 'متوسط الدين',
              _formatAmount(average),
            ),
            _buildStat(isExpenseTab ? 'أعلى مصروف' : 'غير مسددة', _formatAmount(highest)),
            _buildStat('العمليات', '$count', last: true),
          ],
        ),
      ],
    );
  }

  double get _todayTotal {
    final now = DateTime.now();
    return _expenses
        .where((expense) =>
            expense.date.year == now.year &&
            expense.date.month == now.month &&
            expense.date.day == now.day)
        .fold<double>(0, (total, expense) => total + expense.amount);
  }

  double _unpaidDebtTotal(bool owedToMe) => _debts
      .where((debt) => debt.isOwedToMe == owedToMe && !debt.isPaid)
      .fold<double>(0, (total, debt) => total + debt.amount);

  Widget _monthButton(IconData icon, VoidCallback? onPressed) {
    return Material(
      color: const Color(0xFF101915),
      shape: CircleBorder(
        side: BorderSide(
          color: onPressed == null ? const Color(0xFF18231E) : const Color(0xFF26372F),
        ),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: onPressed == null ? Colors.white24 : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String title, String value, {bool last = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(
                  left: BorderSide(color: Color(0xFF26332E)),
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ماذا صرفت؟',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          itemCount: _categories.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            final category = _categories[index];
            final selected = _selectedCategoryId == category.id;
            return InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                setState(() => _selectedCategoryId = category.id);
                _showAddExpenseDialog(category);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF163128)
                      : const Color(0xFF121D18),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: selected ? accent : const Color(0xFF26372F),
                    width: selected ? 1.7 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: category.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Icon(
                        category.icon,
                        color: category.color,
                        size: 27,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentExpenses() {
    final expenses = _monthExpenses;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'آخر العمليات',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        if (expenses.isEmpty)
          _buildEmptyCard(
            icon: Icons.receipt_long,
            title: 'لا توجد مصاريف لهذا الشهر',
            subtitle: 'اختر فئة أعلاه لتسجيل أول مصروف',
          )
        else
          ...expenses.reversed.map((expense) {
            final category = _categories.firstWhere(
              (item) => item.id == expense.categoryId,
              orElse: () => _categories.last,
            );
            return Card(
              color: cardDark,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: category.color.withValues(alpha: 0.15),
                  child: Icon(category.icon, color: category.color),
                ),
                title: Text(
                  expense.note.isEmpty ? category.name : expense.note,
                ),
                subtitle: Text(
                  '${expense.date.day}/${expense.date.month}/${expense.date.year}',
                ),
                trailing: Text(
                  _formatAmount(expense.amount),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildDebtList() {
    if (_debts.isEmpty) {
      return _buildEmptyCard(
        icon: Icons.people_outline,
        title: 'لا توجد ديون مسجلة',
        subtitle: 'استخدم زر الإضافة لتسجيل دين',
      );
    }
    return Column(
      children: _debts.map((debt) {
        return Card(
          color: cardDark,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: accent.withValues(alpha: 0.16),
              child: Icon(
                debt.isOwedToMe ? Icons.call_received : Icons.call_made,
                color: debt.isOwedToMe ? accent : Colors.orangeAccent,
              ),
            ),
            title: Text(debt.person),
            subtitle: Text(
              debt.isPaid ? 'تم السداد' : (debt.isOwedToMe ? 'دين لي' : 'دين عليّ'),
            ),
            trailing: Text(
              _formatAmount(debt.amount),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            onTap: () => setState(() => debt.isPaid = !debt.isPaid),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF26372F)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: accent),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isExpenseTab = _selectedTab == 0;
    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 26, 18, 24),
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildTabs(),
            const SizedBox(height: 24),
            _buildMonthSummary(),
            const SizedBox(height: 28),
            if (isExpenseTab) ...[
              _buildCategoryGrid(),
              const SizedBox(height: 26),
              _buildRecentExpenses(),
            ] else ...[
              Text(
                'سجل الديون',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              _buildDebtList(),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isExpenseTab
            ? () => _showAddExpenseDialog(
                  _categories.firstWhere(
                    (category) => category.id == _selectedCategoryId,
                  ),
                )
            : _showAddDebtDialog,
        backgroundColor: accent,
        icon: const Icon(Icons.add),
        label: Text(isExpenseTab ? 'إضافة مصروف' : 'إضافة دين'),
      ),
    );
  }
}
