import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/domain/repositories/expense_repository.dart';
import 'package:features/src/expense/data/datasources/expense_local_datasource.dart';
import 'package:features/src/expense/data/datasources/expense_remote_datasource.dart';
import 'package:features/src/expense/data/models/expense_dto.dart';
import 'package:features/src/expense/data/mappers/expense_mapper.dart';

@LazySingleton(as: ExpenseRepository)
class ExpenseRepositoryImpl implements ExpenseRepository, SyncHandler {
  ExpenseRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource,
    this._networkInfo,
    this._syncManager,
  ) {
    _syncManager.registerHandler(this);
  }

  final ExpenseLocalDataSource _localDataSource;
  final ExpenseRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;
  final SyncManager _syncManager;

  @override
  String get entityType => 'expense';

  @override
  Future<void> syncItem({
    required String id,
    required String operation,
    required Map<String, dynamic> data,
  }) async {
    // Force sanitize the primary ID if it matches the invalid placeholder
    final safeId = (id == 'current-user-id' || id.isEmpty)
        ? '00000000-0000-0000-0000-000000000000'
        : id;

    AppLogger.i('Syncing $operation for expense: $safeId');

    // 1. Create a clean map and force-sanitize any invalid UUID placeholders
    final Map<String, dynamic> sanitizedData = Map<String, dynamic>.from(data);

    const validPlaceholder = '00000000-0000-0000-0000-000000000000';

    // Scrutinize every string value in the map for the invalid placeholder
    sanitizedData.forEach((key, value) {
      if (value == 'current-user-id') {
        sanitizedData[key] = validPlaceholder;
      }
    });

    // 2. Handle specific key variations for userId
    final rawUserId = sanitizedData['user_id'] ?? sanitizedData['userId'];
    if (rawUserId == null ||
        rawUserId == 'current-user-id' ||
        rawUserId == validPlaceholder) {
      sanitizedData['user_id'] = validPlaceholder;
    } else {
      sanitizedData['user_id'] = rawUserId;
    }

    // Remove the camelCase version to avoid any confusion in fromJson
    sanitizedData.remove('userId');

    // 3. Ensure other required fields have defaults if missing (for legacy data)
    sanitizedData['id'] = (sanitizedData['id'] == 'current-user-id' ||
            sanitizedData['id'] == null)
        ? safeId
        : sanitizedData['id'];
    sanitizedData['category'] ??= 'Other';
    sanitizedData['amount'] ??= 0.0;
    sanitizedData['date'] ??= DateTime.now().toIso8601String();
    sanitizedData['created_at'] ??= sanitizedData['date'];
    sanitizedData['updated_at'] ??= DateTime.now().toIso8601String();

    AppLogger.d('Sanitized payload for Supabase: $sanitizedData');

    try {
      switch (operation) {
        case 'create':
          final dto = ExpenseDto.fromJson(sanitizedData);
          await _remoteDataSource.createExpense(dto);
          break;
        case 'update':
          final dto = ExpenseDto.fromJson(sanitizedData);
          await _remoteDataSource.updateExpense(dto);
          break;
        case 'delete':
          await _remoteDataSource.deleteExpense(safeId);
          break;
      }
      AppLogger.i('✅ Successfully synced $operation for expense: $safeId');
    } catch (e) {
      AppLogger.e('❌ Failed to sync $operation for expense: $safeId. Error: $e',
          error: e);
      rethrow;
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpenses({
    int? limit,
    int? offset,
  }) async {
    try {
      // Always read from local database (offline-first)
      final dtos = await _localDataSource.getExpenses(
        limit: limit,
        offset: offset,
      );

      final expenses = ExpenseMapper.toEntityList(dtos);

      // Try to sync in background if connected
      final isConnected = await _networkInfo.isConnected;
      if (isConnected) {
        _syncFromRemote();
      }

      return Right(expenses);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> getExpenseById(String id) async {
    try {
      final dto = await _localDataSource.getExpenseById(id);
      return Right(ExpenseMapper.toEntity(dto));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> createExpense(Expense expense) async {
    try {
      final dto = ExpenseMapper.toDto(expense);
      await _localDataSource.createExpense(dto);

      // Add to sync queue
      await _syncManager.addToSyncQueue(
        entityType: 'expense',
        entityId: expense.id,
        operation: 'create',
        data: dto.toJson(),
      );

      return Right(expense);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Expense>> updateExpense(Expense expense) async {
    try {
      final dto = ExpenseMapper.toDto(expense);
      await _localDataSource.updateExpense(dto);

      // Add to sync queue
      await _syncManager.addToSyncQueue(
        entityType: 'expense',
        entityId: expense.id,
        operation: 'update',
        data: dto.toJson(),
      );

      return Right(expense);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(String id) async {
    try {
      await _localDataSource.deleteExpense(id);

      // Add to sync queue
      await _syncManager.addToSyncQueue(
        entityType: 'expense',
        entityId: id,
        operation: 'delete',
        data: {'id': id},
      );

      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpensesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final dtos = await _localDataSource.getExpensesByDateRange(
        startDate: startDate,
        endDate: endDate,
      );
      return Right(ExpenseMapper.toEntityList(dtos));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Expense>>> getExpensesByCategory(
    String category,
  ) async {
    try {
      final dtos = await _localDataSource.getExpensesByCategory(category);
      return Right(ExpenseMapper.toEntityList(dtos));
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  Future<void> _syncFromRemote() async {
    try {
      // This would fetch from Supabase and update local DB
      // For now, it's a placeholder
      AppLogger.d('Syncing expenses from remote...');
    } catch (e) {
      AppLogger.e('Failed to sync from remote', error: e);
    }
  }
}
