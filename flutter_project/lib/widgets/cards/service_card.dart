import 'package:flutter/material.dart';

import '../../core/theme/neuralbiz_colors.dart';
import '../../core/theme/neuralbiz_radius.dart';
import '../../core/theme/neuralbiz_typography.dart';
import 'neuralbiz_card.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.title,
    required this.provider,
    required this.price,
    this.onTap,
    this.description,
    this.icon,
  });

  final String title;
  final String provider;
  final String price;
  final VoidCallback? onTap;
  final String? description;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return NeuralBizCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NeuralBizRadius.lg),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: NeuralBizColors.backgroundElevated,
              borderRadius: BorderRadius.circular(NeuralBizRadius.md),
            ),
            child: Icon(icon ?? Icons.handyman_outlined, color: NeuralBizColors.brandPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: NeuralBizTypography.titleMedium.copyWith(color: NeuralBizColors.textPrimary)),
                const SizedBox(height: 4),
                Text(provider, style: NeuralBizTypography.bodySmall.copyWith(color: NeuralBizColors.textSecondary)),
                if (description != null && description!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(description!, style: NeuralBizTypography.bodySmall.copyWith(color: NeuralBizColors.textSecondary)),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(price, style: NeuralBizTypography.labelLarge.copyWith(color: NeuralBizColors.brandPrimary)),
        ],
      ),
    );
  }
}
