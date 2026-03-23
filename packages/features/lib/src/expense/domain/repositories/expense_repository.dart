import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

import 'package:features/src/expense/domain/entities/expense.dart';

abstract class ExpenseRepository {
  Future<Either<Failure, List<Expense>>> getExpenses({
    int? limit,
    int? offset,
  });

  Future<Either<Failure, Expense>> getExpenseById(String id);

  Future<Either<Failure, Expense>> createExpense(Expense expense);

  /// Update an existing expense
  Future<Either<Failure, Expense>> updateExpense(Expense expense);

  /// Delete an expense
  Future<Either<Failure, void>> deleteExpense(String id);

  /// Get expenses by date range
  Future<Either<Failure, List<Expense>>> getExpensesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// Get expenses by category
  Future<Either<Failure, List<Expense>>> getExpensesByCategory(
    String category,
  );
}
