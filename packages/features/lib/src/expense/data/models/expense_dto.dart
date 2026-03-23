import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_dto.freezed.dart';
part 'expense_dto.g.dart';

/// Expense data transfer object
@freezed
class ExpenseDto with _$ExpenseDto {
  const factory ExpenseDto({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required double amount,
    required String category,
    required DateTime date,
    String? note,
    @JsonKey(name: 'receipt_url') String? receiptUrl,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @JsonKey(name: 'is_deleted') @Default(false) bool isDeleted,
    @JsonKey(name: 'is_synced') @Default(false) bool isSynced,
  }) = _ExpenseDto;

  factory ExpenseDto.fromJson(Map<String, dynamic> json) =>
      _$ExpenseDtoFromJson(json);
}
