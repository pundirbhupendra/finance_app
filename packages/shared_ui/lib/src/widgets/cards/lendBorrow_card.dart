import 'package:flutter/material.dart';

import 'package:shared_ui/src/theme/app_colors.dart';
import 'package:shared_ui/src/theme/app_spacing.dart';

/// LendBorrow card widget
class LendBorrowCard extends StatelessWidget {
  const LendBorrowCard({
    required this.personName,
    required this.amount,
    required this.type,
    required this.status,
    required this.date,
    this.note,
    this.onTap,
    super.key,
  });

  final String personName;
  final double amount;
  final String type; // 'lent' or 'borrowed'
  final String status; // 'pending' or 'settled'
  final String date;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isLent = type.toLowerCase() == 'lent';
    final isPending = status.toLowerCase() == 'pending';

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: _getStatusColor(isPending).withValues(alpha: 0.1),
                child: Icon(
                  isLent ? Icons.arrow_upward : Icons.arrow_downward,
                  color: _getStatusColor(isPending),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      personName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(isPending).withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusXs),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: _getStatusColor(isPending),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          date,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.color
                                        ?.withValues(alpha: 0.6),
                                  ),
                        ),
                      ],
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
                  ],
                ),
              ),
              // Amount
              Text(
                '${isLent ? '+' : '-'}₹${amount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: isLent ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(bool isPending) {
    if (!isPending) return AppColors.LendBorrowSettled;
    return type.toLowerCase() == 'lent'
        ? AppColors.LendBorrowLent
        : AppColors.LendBorrowBorrowed;
  }
}
