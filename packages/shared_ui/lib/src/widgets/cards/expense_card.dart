import 'package:flutter/material.dart';

import 'package:shared_ui/src/theme/app_colors.dart';
import 'package:shared_ui/src/theme/app_spacing.dart';

class ExpenseCard extends StatelessWidget {
  const ExpenseCard({
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    this.onTap,
    super.key,
  });

  final double amount;
  final String category;
  final String date;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                // Category icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Icon(
                    _getCategoryIcon(category),
                    color: _getCategoryColor(category),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (note != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          note!,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        date,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                ),
                // Amount
                Text(
                  '-₹${amount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      );

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return AppColors.categoryFood;
      case 'transport':
        return AppColors.categoryTransport;
      case 'shopping':
        return AppColors.categoryShopping;
      case 'entertainment':
        return AppColors.categoryEntertainment;
      case 'health':
        return AppColors.categoryHealth;
      case 'utilities':
        return AppColors.categoryUtilities;
      default:
        return AppColors.categoryOther;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'transport':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.movie;
      case 'health':
        return Icons.local_hospital;
      case 'utilities':
        return Icons.bolt;
      default:
        return Icons.category;
    }
  }
}
