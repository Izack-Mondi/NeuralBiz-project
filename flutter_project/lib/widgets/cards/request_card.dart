import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import 'neuralbiz_card.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.title,
    this.subtitle,
    this.onTap,
    this.badge,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return NeuralBizCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NeuralBizRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (badge != null && badge!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: NeuralBizColors.brandPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(NeuralBizRadius.pill),
              ),
              child: Text(badge!, style: NeuralBizTypography.labelMedium.copyWith(color: NeuralBizColors.brandPrimary)),
            ),
          const SizedBox(height: 10),
          Text(title, style: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary)),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(subtitle!, style: NeuralBizTypography.bodyMedium.copyWith(color: NeuralBizColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}
