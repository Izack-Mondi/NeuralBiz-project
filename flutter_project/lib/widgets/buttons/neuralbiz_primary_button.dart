import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_motion.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import '../common/neuralbiz_pressable.dart';

class NeuralBizPrimaryButton extends StatelessWidget {
  const NeuralBizPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.fullWidth = false,
    this.disabled = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool fullWidth;
  final bool disabled;
  final double height;

  bool get _isDisabled => disabled || loading || onPressed == null;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        else if (icon != null)
          Icon(icon, size: 18, color: Colors.white),
        if ((loading || icon != null)) const SizedBox(width: 8),
        Text(
          label,
          style: NeuralBizTypography.buttonLabel.copyWith(color: Colors.white),
        ),
      ],
    );

    return NeuralBizPressable(
      enabled: !_isDisabled,
      child: AnimatedContainer(
        duration: NeuralBizMotion.duration(context, NeuralBizMotion.fast),
        curve: NeuralBizMotion.curveStandard,
        width: fullWidth ? double.infinity : null,
        height: height,
        constraints: fullWidth ? null : const BoxConstraints(minWidth: 150),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NeuralBizRadius.md),
          gradient: _isDisabled
              ? null
              : const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    NeuralBizColors.brandPrimary,
                    NeuralBizColors.brandPrimaryDark,
                  ],
                ),
          color: _isDisabled ? NeuralBizColors.disabled : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(NeuralBizRadius.md),
            onTap: _isDisabled ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
