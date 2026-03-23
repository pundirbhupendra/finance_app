import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/domain/usecases/create_expense.dart';
import 'package:features/src/expense/domain/usecases/delete_expense.dart';
import 'package:features/src/expense/domain/usecases/get_expenses.dart';
import 'package:features/src/expense/domain/usecases/update_expense.dart';

part 'expense_bloc.freezed.dart';
part 'expense_event.dart';
part 'expense_state.dart';

@injectable
class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  ExpenseBloc(
    this._getExpenses,
    this._createExpense,
    this._updateExpense,
    this._deleteExpense,
  ) : super(const ExpenseState.initial()) {
    on<_LoadExpenses>(_onLoadExpenses);
    on<_CreateExpense>(_onCreateExpense);
    on<_UpdateExpense>(_onUpdateExpense);
    on<_DeleteExpense>(_onDeleteExpense);
  }

  final GetExpenses _getExpenses;
  final CreateExpense _createExpense;
  final UpdateExpense _updateExpense;
  final DeleteExpense _deleteExpense;

  Future<void> _onLoadExpenses(
    _LoadExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseState.loading());

    final result = await _getExpenses(
      GetExpensesParams(
        limit: event.limit,
        offset: event.offset,
      ),
    );

    result.fold(
      (failure) => emit(ExpenseState.error(failure.message)),
      (expenses) => emit(ExpenseState.loaded(expenses)),
    );
  }

  Future<void> _onCreateExpense(
    _CreateExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseState.loading());

    final result = await _createExpense(event.expense);

    result.fold(
      (failure) => emit(ExpenseState.error(failure.message)),
      (expense) {
        // Reload expenses after creation
        add(const ExpenseEvent.loadExpenses());
      },
    );
  }

  Future<void> _onUpdateExpense(
    _UpdateExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseState.loading());

    final result = await _updateExpense(event.expense);

    result.fold(
      (failure) => emit(ExpenseState.error(failure.message)),
      (expense) {
        add(const ExpenseEvent.loadExpenses());
      },
    );
  }

  Future<void> _onDeleteExpense(
    _DeleteExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    emit(const ExpenseState.loading());

    final result = await _deleteExpense(event.id);

    result.fold(
      (failure) => emit(ExpenseState.error(failure.message)),
      (_) {
        add(const ExpenseEvent.loadExpenses());
      },
    );
  }
}
