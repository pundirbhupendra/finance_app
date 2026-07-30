import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:core/core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_ui/shared_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:features/src/expense/data/services/gemini_receipt_scanner.dart';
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
  final _imagePicker = ImagePicker();

  String _selectedCategory = 'Food';
  DateTime _selectedDate = DateTime.now();
  final bool _isLoading = false;
  File? _receiptImage;
  bool _isScanningReceipt = false;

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

  Future<void> _pickAndScanReceipt(ImageSource source) async {
    final image = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 2048,
    );
    if (image == null || !mounted) return;

    final receipt = File(image.path);
    setState(() {
      _receiptImage = receipt;
      _isScanningReceipt = true;
    });

    try {
      final result = await GeminiReceiptScanner().scan(receipt);
      if (!mounted) return;

      setState(() {
        if (result.amount != null) {
          _amountController.text = result.amount!.toStringAsFixed(2);
        }
        if (result.date != null) _selectedDate = result.date!;
        if (result.category != null && _categories.contains(result.category)) {
          _selectedCategory = result.category!;
        }
        if (result.merchantName != null && _noteController.text.trim().isEmpty) {
          _noteController.text = result.merchantName!;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt details added to the form.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not scan receipt: $error')),
      );
         print('Error scanning receipt: $error');
    } finally {
      if (mounted) setState(() => _isScanningReceipt = false);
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
      receiptUrl: widget.expense?.receiptUrl,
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
            Text(
              'Scan receipt',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_receiptImage != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.sm),
                child: Image.file(
                  _receiptImage!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isScanningReceipt
                        ? null
                        : () => _pickAndScanReceipt(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isScanningReceipt
                        ? null
                        : () => _pickAndScanReceipt(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),
            if (_isScanningReceipt) ...[
              const SizedBox(height: AppSpacing.sm),
              const LinearProgressIndicator(),
              const SizedBox(height: AppSpacing.sm),
              const Text('Reading receipt with AI...'),
            ],
            const SizedBox(height: AppSpacing.md),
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
                  initialValue: _selectedCategory,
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
