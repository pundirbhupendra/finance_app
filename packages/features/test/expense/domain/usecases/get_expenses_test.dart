import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:features/features.dart';
import 'package:features/src/expense/domain/repositories/expense_repository.dart';
import 'package:features/src/expense/domain/usecases/get_expenses.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockExpenseRepository extends Mock implements ExpenseRepository {}

void main() {
  late GetExpenses useCase;
  late MockExpenseRepository mockRepository;

  setUp(() {
    mockRepository = MockExpenseRepository();
    useCase = GetExpenses(mockRepository);
  });

  group('GetExpenses', () {
    final tExpenses = [
      Expense(
        id: '1',
        userId: 'user1',
        amount: 100.0,
        category: 'Food',
        date: DateTime(2024, 1, 1),
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      ),
      Expense(
        id: '2',
        userId: 'user1',
        amount: 200.0,
        category: 'Transport',
        date: DateTime(2024, 1, 2),
        createdAt: DateTime(2024, 1, 2),
        updatedAt: DateTime(2024, 1, 2),
      ),
    ];

    test('should get expenses from repository', () async {
      // arrange
      when(() => mockRepository.getExpenses(
              limit: any(named: 'limit'), offset: any(named: 'offset')))
          .thenAnswer((_) async => Right(tExpenses));

      // act
      final result = await useCase(const GetExpensesParams());

      // assert
      expect(result, Right(tExpenses));
      verify(() => mockRepository.getExpenses(limit: null, offset: null))
          .called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return failure when repository fails', () async {
      // arrange
      const tFailure = CacheFailure(message: 'Database error');
      when(() => mockRepository.getExpenses(
              limit: any(named: 'limit'), offset: any(named: 'offset')))
          .thenAnswer((_) async => const Left(tFailure));

      // act
      final result = await useCase(const GetExpensesParams());

      // assert
      expect(result, const Left(tFailure));
      verify(() => mockRepository.getExpenses(limit: null, offset: null))
          .called(1);
      verifyNoMoreInteractions(mockRepository);
    });
  });
}
