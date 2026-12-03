import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizBadge extends StatelessWidget {
  const NeuralBizBadge({
    super.key,
    required this.label,
    this.color = NeuralBizColors.successSoft,
    this.textColor = NeuralBizColors.brandPrimary,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(NeuralBizRadius.pill),
      ),
      child: Text(
        label,
        style: NeuralBizTypography.labelMedium.copyWith(color: textColor),
      ),
    );
  }
}
