import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_typography.dart';

class NeuralBizSectionHeader extends StatelessWidget {
  const NeuralBizSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary)),
              subtitle?.isNotEmpty == true
                  ? Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(subtitle!, style: NeuralBizTypography.bodySmall.copyWith(color: NeuralBizColors.textSecondary)),
                    )
                  : const SizedBox.shrink(),
            ],
          ),
        ),
        action ?? const SizedBox.shrink(),
      ],
    );
  }
}
