import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizTextField extends StatelessWidget {
  const NeuralBizTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.enabled = true,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? labelText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && labelText!.isNotEmpty) ...[
          Text(
            labelText!,
            style: NeuralBizTypography.labelLarge.copyWith(
              color: NeuralBizColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscureText,
          keyboardType: keyboardType,
          enabled: enabled,
          maxLines: maxLines,
          style: NeuralBizTypography.bodyMedium.copyWith(
            color: NeuralBizColors.textPrimary,
          ),
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: NeuralBizTypography.bodyMedium.copyWith(
              color: NeuralBizColors.textMuted,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: NeuralBizColors.textSecondary)
                : null,
            suffixIcon: suffixIcon,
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.danger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.danger),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.disabled),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
              borderSide: const BorderSide(color: NeuralBizColors.brandPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
