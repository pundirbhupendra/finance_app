import 'package:bloc_test/bloc_test.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/domain/usecases/create_expense.dart';
import 'package:features/src/expense/domain/usecases/delete_expense.dart';
import 'package:features/src/expense/domain/usecases/get_expenses.dart';
import 'package:features/src/expense/domain/usecases/update_expense.dart';
import 'package:features/src/expense/presentation/bloc/expense_bloc.dart';

class MockGetExpenses extends Mock implements GetExpenses {}

class MockCreateExpense extends Mock implements CreateExpense {}

class MockUpdateExpense extends Mock implements UpdateExpense {}

class MockDeleteExpense extends Mock implements DeleteExpense {}

void main() {
  late ExpenseBloc bloc;
  late MockGetExpenses mockGetExpenses;
  late MockCreateExpense mockCreateExpense;
  late MockUpdateExpense mockUpdateExpense;
  late MockDeleteExpense mockDeleteExpense;

  setUpAll(() {
    registerFallbackValue(const GetExpensesParams());
  });

  setUp(() {
    mockGetExpenses = MockGetExpenses();
    mockCreateExpense = MockCreateExpense();
    mockUpdateExpense = MockUpdateExpense();
    mockDeleteExpense = MockDeleteExpense();

    bloc = ExpenseBloc(
      mockGetExpenses,
      mockCreateExpense,
      mockUpdateExpense,
      mockDeleteExpense,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('ExpenseBloc', () {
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
    ];

    test('initial state should be ExpenseState.initial()', () {
      expect(bloc.state, const ExpenseState.initial());
    });

    blocTest<ExpenseBloc, ExpenseState>(
      'should emit [loading, loaded] when LoadExpenses is successful',
      build: () {
        when(() => mockGetExpenses(any()))
            .thenAnswer((_) async => Right(tExpenses));
        return bloc;
      },
      act: (bloc) => bloc.add(const ExpenseEvent.loadExpenses()),
      expect: () => [
        const ExpenseState.loading(),
        ExpenseState.loaded(tExpenses),
      ],
      verify: (_) {
        verify(() => mockGetExpenses(any())).called(1);
      },
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'should emit [loading, error] when LoadExpenses fails',
      build: () {
        when(() => mockGetExpenses(any())).thenAnswer(
            (_) async => const Left(CacheFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const ExpenseEvent.loadExpenses()),
      expect: () => [
        const ExpenseState.loading(),
        const ExpenseState.error('Error'),
      ],
      verify: (_) {
        verify(() => mockGetExpenses(any())).called(1);
      },
    );
  });
}
