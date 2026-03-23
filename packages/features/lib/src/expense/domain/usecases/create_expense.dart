import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/domain/repositories/expense_repository.dart';

@injectable
class CreateExpense extends UseCase<Expense, Expense> {
  const CreateExpense(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, Expense>> call(Expense params) {
    return _repository.createExpense(params);
  }
}
