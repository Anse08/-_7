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
  static const Color bgDark = Color(0xFF121212);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(backgroundColor: bgDark);
  }
}
