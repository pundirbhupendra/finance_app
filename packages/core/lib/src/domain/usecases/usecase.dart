import 'package:core/src/domain/failures/failure.dart';
import 'package:dartz/dartz.dart';


abstract class UseCase<Type, Params> {
  const UseCase();

  /// Execute the use case
  Future<Either<Failure, Type>> call(Params params);
}

/// Use case with no parameters
// ignore: one_member_abstracts, avoid_types_as_parameter_names
abstract class NoParamsUseCase<Type> {
  const NoParamsUseCase();

  Future<Either<Failure, Type>> call();
}
class NoParams {
  const NoParams();
}
