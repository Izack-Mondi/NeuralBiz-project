import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizSearchField extends StatelessWidget {
  const NeuralBizSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search',
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textMuted),
        prefixIcon: const Icon(Icons.search_rounded, color: NeuralBizColors.textSecondary),
        filled: true,
        fillColor: NeuralBizColors.backgroundElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
      ),
    );
  }
}
