import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/domain/repositories/expense_repository.dart';

@injectable
class GetExpenses extends UseCase<List<Expense>, GetExpensesParams> {
  const GetExpenses(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, List<Expense>>> call(GetExpensesParams params) {
    return _repository.getExpenses(
      limit: params.limit,
      offset: params.offset,
    );
  }
}

class GetExpensesParams {
  const GetExpensesParams({
    this.limit,
    this.offset,
  });

  final int? limit;
  final int? offset;
}
