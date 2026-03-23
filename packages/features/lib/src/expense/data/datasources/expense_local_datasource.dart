// ignore: implementation_imports
import 'package:core/src/infrastructure/storage/database.dart';
// ignore: depend_on_referenced_packages
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/expense/data/models/expense_dto.dart';

@injectable
class ExpenseLocalDataSource {
  const ExpenseLocalDataSource(this._database);

  final AppDatabase _database;

  Future<List<ExpenseDto>> getExpenses({
    int? limit,
    int? offset,
  }) async {
    final query = _database.select(_database.expenses)
      ..where((tbl) => tbl.isDeleted.equals(false))
      ..orderBy([
        (tbl) => OrderingTerm.desc(tbl.date),
      ]);

    if (limit != null) {
      query.limit(limit, offset: offset);
    }

    final results = await query.get();
    return results.map(_toDto).toList();
  }

  Future<ExpenseDto> getExpenseById(String id) async {
    final result = await (_database.select(_database.expenses)..where((tbl) => tbl.id.equals(id))).getSingle();

    return _toDto(result);
  }

  Future<void> createExpense(ExpenseDto dto) async {
    await _database.into(_database.expenses).insert(
          ExpensesCompanion.insert(
            id: dto.id,
            userId: dto.userId,
            amount: dto.amount,
            category: dto.category,
            date: dto.date,
            note: Value(dto.note),
            receiptUrl: Value(dto.receiptUrl),
            createdAt: Value(dto.createdAt),
            updatedAt: Value(dto.updatedAt),
            isDeleted: Value(dto.isDeleted),
            isSynced: Value(dto.isSynced),
          ),
        );
  }

  Future<void> updateExpense(ExpenseDto dto) async {
    await (_database.update(_database.expenses)..where((tbl) => tbl.id.equals(dto.id))).write(
      ExpensesCompanion(
        amount: Value(dto.amount),
        category: Value(dto.category),
        date: Value(dto.date),
        note: Value(dto.note),
        receiptUrl: Value(dto.receiptUrl),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<void> deleteExpense(String id) async {
    // Soft delete
    await (_database.update(_database.expenses)..where((tbl) => tbl.id.equals(id))).write(
      ExpensesCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
        isSynced: const Value(false),
      ),
    );
  }

  Future<List<ExpenseDto>> getExpensesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final results = await (_database.select(_database.expenses)
          ..where((tbl) => tbl.date.isBiggerOrEqualValue(startDate) & tbl.date.isSmallerOrEqualValue(endDate) & tbl.isDeleted.equals(false))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.date),
          ]))
        .get();

    return results.map(_toDto).toList();
  }

  Future<List<ExpenseDto>> getExpensesByCategory(String category) async {
    final results = await (_database.select(_database.expenses)
          ..where((tbl) => tbl.category.equals(category) & tbl.isDeleted.equals(false))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.date),
          ]))
        .get();

    return results.map(_toDto).toList();
  }

  ExpenseDto _toDto(Expense expense) {
    return ExpenseDto(
      id: expense.id,
      userId: expense.userId,
      amount: expense.amount,
      category: expense.category,
      date: expense.date,
      note: expense.note,
      receiptUrl: expense.receiptUrl,
      createdAt: expense.createdAt,
      updatedAt: expense.updatedAt,
      isDeleted: expense.isDeleted,
      isSynced: expense.isSynced,
    );
  }
}
