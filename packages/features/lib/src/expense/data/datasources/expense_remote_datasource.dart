import 'package:injectable/injectable.dart';
// ignore: depend_on_referenced_packages
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:features/src/expense/data/models/expense_dto.dart';

@injectable
class ExpenseRemoteDataSource {
  const ExpenseRemoteDataSource(this._supabase);

  final SupabaseClient _supabase;

  Future<List<ExpenseDto>> getExpenses({
    int? limit,
    int? offset,
  }) async {
    var query = _supabase.from('expenses').select().eq('is_deleted', false).order('date', ascending: false);

    if (limit != null) {
      query = query.limit(limit);
    }

    if (offset != null) {
      query = query.range(offset, offset + (limit ?? 20) - 1);
    }

    final response = await query;
    return (response as List).map((json) => ExpenseDto.fromJson(json as Map<String, dynamic>)).toList();
  }

  Future<ExpenseDto> createExpense(ExpenseDto dto) async {
    final response = await _supabase.from('expenses').insert(dto.toJson()).select().single();

    return ExpenseDto.fromJson(response as Map<String, dynamic>);
  }

  Future<ExpenseDto> updateExpense(ExpenseDto dto) async {
    final response = await _supabase.from('expenses').update(dto.toJson()).eq('id', dto.id).select().single();

    return ExpenseDto.fromJson(response as Map<String, dynamic>);
  }

  Future<void> deleteExpense(String id) async {
    await _supabase.from('expenses').update({'is_deleted': true, 'updated_at': DateTime.now().toIso8601String()}).eq('id', id);
  }
}
