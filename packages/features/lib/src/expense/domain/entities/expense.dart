import 'package:core/core.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense.freezed.dart';

@freezed
abstract class Expense extends BaseEntity with _$Expense {
  const factory Expense({
    required String id,
    required String userId,
    required double amount,
    required String category,
    required DateTime date,
    String? note,
    String? receiptUrl,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isDeleted,
    @Default(false) bool isSynced,
  }) = _Expense;

  const Expense._();

  @override
  List<Object?> get props => [
        id,
        userId,
        amount,
        category,
        date,
        note,
        receiptUrl,
        createdAt,
        updatedAt,
        isDeleted,
        isSynced,
      ];
}
