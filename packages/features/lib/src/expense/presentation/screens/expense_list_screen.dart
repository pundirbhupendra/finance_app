import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_ui/shared_ui.dart';

import 'package:features/src/expense/presentation/bloc/expense_bloc.dart';
import 'package:features/src/expense/presentation/screens/expense_form_screen.dart';
import 'package:features/src/expense/presentation/screens/month_details_screen.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: [
          IconButton(
            tooltip: 'Monthly details',
            icon: const Icon(Icons.bar_chart_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                    value: context.read<ExpenseBloc>(),
                    child: const MonthDetailsScreen(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Implement filter
            },
          ),
        ],
      ),
      body: BlocBuilder<ExpenseBloc, ExpenseState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(
              child: Text('No expenses yet'),
            ),
            loading: () => const LoadingIndicator(
              message: 'Loading expenses...',
            ),
            loaded: (expenses) {
              if (expenses.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 64,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.3),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No expenses yet',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap + to add your first expense',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<ExpenseBloc>().add(
                        const ExpenseEvent.loadExpenses(),
                      );
                },
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: expenses.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return ExpenseCard(
                      amount: expense.amount,
                      category: expense.category,
                      date: expense.date.toRelativeString(),
                      note: expense.note,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ExpenseFormScreen(
                              expense: expense,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
            error: (message) => ErrorView(
              message: message,
              onRetry: () {
                context.read<ExpenseBloc>().add(
                      const ExpenseEvent.loadExpenses(),
                    );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          debugPrint('FAB Pressed: Attempting navigation to ExpenseFormScreen');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Navigating to Add Expense...')),
          );
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) {
                debugPrint('Route Builder: Creating ExpenseFormScreen');
                return const ExpenseFormScreen();
              },
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
