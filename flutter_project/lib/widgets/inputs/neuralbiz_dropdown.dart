import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizDropdown<T> extends StatelessWidget {
  const NeuralBizDropdown({
    super.key,
    required this.items,
    required this.value,
    this.hint,
    this.onChanged,
    this.labelText,
  });

  final List<DropdownMenuItem<T>> items;
  final T? value;
  final String? hint;
  final ValueChanged<T?>? onChanged;
  final String? labelText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && labelText!.isNotEmpty) ...[
          Text(labelText!, style: NeuralBizTypography.labelLarge.copyWith(color: NeuralBizColors.textPrimary)),
          const SizedBox(height: 8),
        ],
        DropdownButtonFormField<T>(
          initialValue: value,
          hint: hint != null ? Text(hint!, style: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textMuted)) : null,
          items: items,
          onChanged: onChanged,
          icon: const Icon(Icons.expand_more_rounded, color: NeuralBizColors.textSecondary),
          decoration: InputDecoration(
            filled: true,
            fillColor: NeuralBizColors.backgroundElevated,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.brandPrimary),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          dropdownColor: NeuralBizColors.backgroundElevated,
          style: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textPrimary),
        ),
      ],
    );
  }
}
