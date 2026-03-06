import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:shared_ui/src/theme/app_spacing.dart';

class AmountInput extends StatelessWidget {
  const AmountInput({
    required this.label,
    this.controller,
    this.onChanged,
    this.errorText,
    this.currencySymbol = '₹',
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onChanged: onChanged,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            decoration: InputDecoration(
              hintText: '0.00',
              errorText: errorText,
              prefixIcon: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  currencySymbol,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
        ],
      );
}
