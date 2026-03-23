import 'package:features/src/expense/domain/entities/expense.dart';
import 'package:features/src/expense/data/models/expense_dto.dart';

/// Mapper between Expense entity and ExpenseDto
class ExpenseMapper {
  const ExpenseMapper._();

  /// Convert DTO to entity
  static Expense toEntity(ExpenseDto dto) {
    return Expense(
      id: dto.id,
      userId: dto.userId,
      amount: dto.amount,
      category: dto.category,
      date: dto.date,
      note: dto.note,
      receiptUrl: dto.receiptUrl,
      createdAt: dto.createdAt,
      updatedAt: dto.updatedAt,
      isDeleted: dto.isDeleted,
      isSynced: dto.isSynced,
    );
  }

  /// Convert entity to DTO
  static ExpenseDto toDto(Expense entity) {
    return ExpenseDto(
      id: entity.id,
      userId: entity.userId,
      amount: entity.amount,
      category: entity.category,
      date: entity.date,
      note: entity.note,
      receiptUrl: entity.receiptUrl,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      isDeleted: entity.isDeleted,
      isSynced: entity.isSynced,
    );
  }

  /// Convert list of DTOs to entities
  static List<Expense> toEntityList(List<ExpenseDto> dtos) {
    return dtos.map(toEntity).toList();
  }

  /// Convert list of entities to DTOs
  static List<ExpenseDto> toDtoList(List<Expense> entities) {
    return entities.map(toDto).toList();
  }
}
