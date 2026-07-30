part of 'expense_bloc.dart';

/// Expense events
@freezed
abstract class ExpenseEvent with _$ExpenseEvent {
  const factory ExpenseEvent.loadExpenses({
    int? limit,
    int? offset,
  }) = _LoadExpenses;

  const factory ExpenseEvent.createExpense(Expense expense) = _CreateExpense;

  const factory ExpenseEvent.updateExpense(Expense expense) = _UpdateExpense;

  const factory ExpenseEvent.deleteExpense(String id) = _DeleteExpense;
}
