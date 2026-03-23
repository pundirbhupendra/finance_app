import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core/core.dart';
import 'package:shared_ui/shared_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/presentation/bloc/expense_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    this.expense,
    super.key,
  });

  final Expense? expense;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  final List<String> _categories = [
    'Food',
    'Transport',
    'Shopping',
    'Entertainment',
    'Health',
    'Utilities',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _amountController.text = widget.expense!.amount.toString();
      _noteController.text = widget.expense!.note ?? '';
      _selectedCategory = widget.expense!.category;
      _selectedDate = widget.expense!.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null) return;

    final expense = Expense(
      id: widget.expense?.id ?? const Uuid().v4(),
      userId: Supabase.instance.client.auth.currentUser?.id ??
          '00000000-0000-0000-0000',
      amount: amount,
      category: _selectedCategory,
      date: _selectedDate,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      createdAt: widget.expense?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.expense == null) {
      context.read<ExpenseBloc>().add(
            ExpenseEvent.createExpense(expense),
          );
    } else {
      context.read<ExpenseBloc>().add(
            ExpenseEvent.updateExpense(expense),
          );
    }

    Navigator.of(context).pop();
  }

  void _deleteExpense() {
    if (widget.expense == null) return;

    context.read<ExpenseBloc>().add(
          ExpenseEvent.deleteExpense(widget.expense!.id),
        );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('Building ExpenseFormScreen');
    final isEditing = widget.expense != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                ConfirmationDialog.show(
                  context: context,
                  title: 'Delete Expense',
                  message: 'Are you sure you want to delete this expense?',
                  confirmText: 'Delete',
                  isDestructive: true,
                  onConfirm: _deleteExpense,
                );
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AmountInput(
              label: 'Amount',
              controller: _amountController,
              errorText: _amountController.text.isEmpty
                  ? null
                  : double.tryParse(_amountController.text) == null
                      ? 'Please enter a valid amount'
                      : null,
            ),
            const SizedBox(height: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _selectedDate.toFormattedDate(),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextInput(
              label: 'Note (Optional)',
              controller: _noteController,
              hintText: 'Add a note...',
              maxLines: 3,
              prefixIcon: Icons.note,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              onPressed: _saveExpense,
              label: isEditing ? 'Update Expense' : 'Add Expense',
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
