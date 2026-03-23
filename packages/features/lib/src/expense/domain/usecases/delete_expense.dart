import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import 'package:features/src/expense/domain/repositories/expense_repository.dart';

@injectable
class DeleteExpense extends UseCase<void, String> {
  const DeleteExpense(this._repository);

  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, void>> call(String params) {
    return _repository.deleteExpense(params);
  }
}
