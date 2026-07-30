import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/presentation/bloc/expense_bloc.dart';

class MonthDetailsScreen extends StatefulWidget {
  const MonthDetailsScreen({super.key});

  @override
  State<MonthDetailsScreen> createState() => _MonthDetailsScreenState();
}

class _MonthDetailsScreenState extends State<MonthDetailsScreen> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  int _touchedIndex = -1;

  void _changeMonth(int offset) {
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + offset);
    final current = DateTime(DateTime.now().year, DateTime.now().month);
    if (next.isAfter(current)) return;
    setState(() {
      _selectedMonth = next;
      _touchedIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('MMMM yyyy').format(_selectedMonth)),
        actions: [
          IconButton(
            tooltip: 'Previous month',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          IconButton(
            tooltip: 'Next month',
            icon: const Icon(Icons.chevron_right),
            onPressed: _selectedMonth.year == DateTime.now().year &&
                    _selectedMonth.month == DateTime.now().month
                ? null
                : () => _changeMonth(1),
          ),
        ],
      ),
      body: BlocBuilder<ExpenseBloc, ExpenseState>(
        builder: (context, state) => state.when(
          initial: () => const Center(child: CircularProgressIndicator()),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (message) => Center(child: Text(message)),
          loaded: (expenses) => _MonthDetailsBody(
            expenses: expenses.where(_isInSelectedMonth).toList(),
            touchedIndex: _touchedIndex,
            onTouched: (index) => setState(() => _touchedIndex = index),
          ),
        ),
      ),
    );
  }

  bool _isInSelectedMonth(Expense expense) =>
      expense.date.year == _selectedMonth.year &&
      expense.date.month == _selectedMonth.month;
}

class _MonthDetailsBody extends StatelessWidget {
  const _MonthDetailsBody({
    required this.expenses,
    required this.touchedIndex,
    required this.onTouched,
  });

  final List<Expense> expenses;
  final int touchedIndex;
  final ValueChanged<int> onTouched;

  static const _colors = [
    Color(0xFF6750A4),
    Color(0xFF006C4C),
    Color(0xFFB3261E),
    Color(0xFF006A6A),
    Color(0xFF7D5700),
    Color(0xFF415F91),
    Color(0xFF765A00),
  ];

  @override
  Widget build(BuildContext context) {
    final total = expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final categories = _categoryTotals();
    final currency = NumberFormat.currency(symbol: '\u20B9', decimalDigits: 0);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SummaryCard(
          total: total,
          count: expenses.length,
          currency: currency,
        ),
        const SizedBox(height: 20),
        if (categories.isEmpty)
          const _EmptyMonth()
        else ...[
          Text('Spending breakdown', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          SizedBox(
            height: 230,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 52,
                sectionsSpace: 3,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    if (!event.isInterestedForInteractions ||
                        response?.touchedSection == null) {
                      onTouched(-1);
                      return;
                    }
                    onTouched(response!.touchedSection!.touchedSectionIndex);
                  },
                ),
                sections: [
                  for (var index = 0; index < categories.length; index++)
                    PieChartSectionData(
                      color: _colors[index % _colors.length],
                      value: categories[index].amount,
                      title: touchedIndex == index
                          ? currency.format(categories[index].amount)
                          : '',
                      radius: touchedIndex == index ? 68 : 58,
                      titleStyle: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              duration: const Duration(milliseconds: 250),
            ),
          ),
          const SizedBox(height: 20),
          Text('Category details', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (var index = 0; index < categories.length; index++)
            _CategoryRow(
              category: categories[index],
              color: _colors[index % _colors.length],
              percentage: categories[index].amount / total,
              currency: currency,
            ),
        ],
      ],
    );
  }

  List<_CategoryTotal> _categoryTotals() {
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (amount) => amount + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final categories = totals.entries
        .map((entry) => _CategoryTotal(entry.key, entry.value))
        .toList();
    categories.sort((a, b) => b.amount.compareTo(a.amount));
    return categories;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.total,
    required this.count,
    required this.currency,
  });

  final double total;
  final int count;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [colors.primary, colors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Text('Total spent', style: TextStyle(color: colors.onPrimary)),
          const SizedBox(height: 8),
          Text(
            currency.format(total),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '$count transaction${count == 1 ? '' : 's'}',
            style: TextStyle(color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.color,
    required this.percentage,
    required this.currency,
  });

  final _CategoryTotal category;
  final Color color;
  final double percentage;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(backgroundColor: color, radius: 8),
      title: Text(category.name),
      subtitle: LinearProgressIndicator(value: percentage, color: color),
      trailing: Text('${currency.format(category.amount)}\n${(percentage * 100).toStringAsFixed(1)}%'),
      isThreeLine: true,
    );
  }
}

class _EmptyMonth extends StatelessWidget {
  const _EmptyMonth();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 64),
        child: Center(child: Text('No expenses recorded this month.')),
      );
}

class _CategoryTotal {
  const _CategoryTotal(this.name, this.amount);

  final String name;
  final double amount;
}
